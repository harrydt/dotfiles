local M = {}

local function file_ref()
	local path = vim.api.nvim_buf_get_name(0)
	if path == "" or vim.bo.buftype ~= "" then
		vim.notify("Open a file to copy its reference", vim.log.levels.WARN)
		return
	end
	local root = vim.fs.root(0, ".git") or vim.fn.getcwd()
	return vim.fs.relpath(root, path) or path
end

local function copy(text, label)
	vim.fn.setreg("+", text, "c")
	vim.notify("Copied " .. label)
end

function M.file()
	local path = file_ref()
	if path then copy(path, path) end
end

function M.line()
	local path = file_ref()
	if not path then return end
	local ref = path .. ":" .. vim.fn.line(".")
	copy(ref, ref)
end

function M.selection()
	local path = file_ref()
	if not path then return end
	local anchor, cursor = vim.fn.getpos("v"), vim.fn.getpos(".")
	local lines = vim.fn.getregion(anchor, cursor, { type = vim.fn.mode() })
	local first = math.min(anchor[2], cursor[2])
	local ref = ("%s:%d-%d"):format(path, first, first + #lines - 1)
	copy(ref .. "\n" .. table.concat(lines, "\n"), ref)
	vim.cmd.normal({ "\27", bang = true })
end

function M.diagnostics()
	local path = file_ref()
	if not path then return end
	local diagnostics = vim.diagnostic.get(0)
	if #diagnostics == 0 then
		vim.notify("No diagnostics in this buffer")
		return
	end
	table.sort(diagnostics, function(a, b)
		if a.lnum == b.lnum then return a.col < b.col end
		return a.lnum < b.lnum
	end)
	local lines = {}
	for _, d in ipairs(diagnostics) do
		local source = d.source and (" [" .. d.source .. "]") or ""
		lines[#lines + 1] = ("%s:%d:%d %s%s: %s"):format(
			path, d.lnum + 1, d.col + 1, vim.diagnostic.severity[d.severity], source, d.message
		)
	end
	copy(table.concat(lines, "\n"), #lines .. " diagnostics for " .. path)
end

function M.review()
	local root = vim.fs.root(0, ".git")
	if not root then
		vim.notify("No Git worktree for this buffer", vim.log.levels.WARN)
		return
	end
	require("diffview").open({}, root)
end

return M
