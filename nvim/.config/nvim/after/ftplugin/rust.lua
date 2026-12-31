local function map(key, command, desc)
	vim.keymap.set("n", key, "<cmd>RustLsp " .. command .. "<CR>", { buffer = true, silent = true, desc = desc })
end

map("<localleader>r", "runnables", "Runnables")
map("<localleader>p", "parentModule", "Parent module")
map("<localleader>s", "ssr", "Structural search and replace")
map("<localleader>e", "expandMacro", "Expand macro")
map("<localleader>c", "codeAction", "Code action")
map("<localleader>d", "debuggables", "Debuggables")
map("<localleader>E", "explainError", "Explain error")

vim.api.nvim_create_autocmd("LspAttach", {
	buffer = 0,
	callback = function()
		map("K", "hover actions", "Hover actions")
		map("J", "joinLines", "Join lines")
	end,
})
