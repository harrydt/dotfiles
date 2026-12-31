local M = {}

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

function M.get_default_branch_name()
	local res = vim.system({ "git", "rev-parse", "--verify", "main" }):wait()
	return res.code == 0 and "main" or "master"
end

return M
