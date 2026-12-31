local M = {}

-- Map an Ex command in the current buffer only.
function M.buf_cmd(lhs, command, desc, mode)
	vim.keymap.set(mode or "n", lhs, "<cmd>" .. command .. "<CR>", { buffer = true, silent = true, desc = desc })
end

-- Prefer the deepest matching LSP workspace, then project markers, then cwd.
function M.get_root()
	local path = vim.uv.fs_realpath(vim.api.nvim_buf_get_name(0))
	local root
	if path then
		for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
			local folders = client.workspace_folders
			local paths = folders and vim.tbl_map(function(folder)
				return vim.uri_to_fname(folder.uri)
			end, folders) or { client.root_dir }
			for _, dir in ipairs(paths) do
				local candidate = vim.uv.fs_realpath(dir)
				if candidate and vim.fs.relpath(candidate, path) and (not root or #candidate > #root) then
					root = candidate
				end
			end
		end
	end
	return root or vim.fs.root(path or vim.uv.cwd(), { ".git", "lua" }) or vim.uv.cwd()
end

---@param on_attach fun(client, buffer)
function M.on_attach(on_attach)
	vim.api.nvim_create_autocmd("LspAttach", {
		callback = function(args)
			local client = vim.lsp.get_client_by_id(args.data.client_id)
			if client then
				on_attach(client, args.buf)
			end
		end,
	})
end

function M.default_branch_ref()
	-- Git resolves origin/HEAD to the remote's default branch without fetching.
	for _, ref in ipairs({ "origin/HEAD", "origin/main", "origin/master", "main", "master" }) do
		local result = vim.system({ "git", "rev-parse", "--verify", "--quiet", ref .. "^{commit}" }):wait()
		if result.code == 0 then
			return ref
		end
	end
	vim.notify("No default branch found. Check git remote set-head origin -a", vim.log.levels.WARN)
end

return M
