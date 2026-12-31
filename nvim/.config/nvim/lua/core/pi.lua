local M = {}

local function run(argv, input)
	local result = vim.system(argv, { stdin = input, text = true }):wait(1500)
	if result.code == 0 then return result.stdout end
end

local function foreground_pi(tty)
	-- tmux reports Node for Pi. Check the foreground process group leader instead.
	local rows = run({ "ps", "-t", tty, "-o", "pid=,tpgid=,comm=" })
	for row in (rows or ""):gmatch("[^\n]+") do
		local pid, foreground, command = row:match("^%s*(%d+)%s+(%d+)%s+(.+)$")
		if pid and pid == foreground then return vim.fs.basename(command) == "pi" end
	end
	return false
end

local function target()
	local source = vim.env.TMUX_PANE
	if not (vim.env.TMUX and source and vim.fn.executable("tmux") == 1) then
		return nil, "Open Neovim in a Workmux tmux session to paste into Pi"
	end
	local root = vim.fs.root(0, ".git")
	if not root then return nil, "No Git worktree for this buffer" end

	-- Resolve from Neovim's own pane, never from the most recently active client.
	local format = table.concat({
		"#{pane_id}", "#{pane_tty}", "#{pane_dead}", "#{pane_in_mode}",
		"#{pane_input_off}", "#{bracket_paste_flag}", "#{pane_current_path}",
	}, "\t")
	local rows = run({
		"tmux", "list-panes", "-s", "-t", source, "-f", "#{==:#{window_name},agent}", "-F", format,
	})
	if not rows or rows == "" then return nil, "No agent window in this tmux session" end
	local panes = vim.split(rows, "\n", { trimempty = true })
	if #panes ~= 1 then return nil, "Expected exactly one agent pane in this session" end
	local pane, tty, dead, in_mode, input_off, bracketed, path = unpack(vim.split(panes[1], "\t"))
	if pane == source or dead ~= "0" or in_mode ~= "0" or input_off ~= "0" or bracketed ~= "1" then
		return nil, "Agent pane unavailable or bracketed paste disabled"
	end
	local agent_root = path and path:sub(1, 1) == "/" and vim.fs.root(path, ".git")
	local real_root = vim.uv.fs_realpath(root)
	if not real_root or not agent_root or vim.uv.fs_realpath(agent_root) ~= real_root then
		return nil, "Agent and buffer are not in the same Git worktree"
	end
	if not foreground_pi(tty) then return nil, "Pi is not in the foreground of the agent pane" end
	return pane
end

function M.paste(text)
	-- Never let copied terminal escapes terminate bracketed paste early.
	if text:find("[%z\1-\8\11-\31\127]") then
		return nil, "Cannot paste terminal control characters into Pi"
	end
	local pane, err = target()
	if not pane then return nil, err end

	local name = "nvim-pi-" .. vim.fn.getpid() .. "-" .. vim.uv.hrtime()
	local loaded = run({ "tmux", "load-buffer", "-b", name, "-" }, text)
	if not loaded then return nil, "Failed to load the tmux paste buffer" end
	-- -p brackets the paste, -r preserves newlines, -d deletes our named buffer.
	local pasted = run({ "tmux", "paste-buffer", "-dpr", "-b", name, "-t", pane })
	if not pasted then
		run({ "tmux", "delete-buffer", "-b", name })
		return nil, "Failed to paste into the agent pane"
	end
	return true
end

return M
