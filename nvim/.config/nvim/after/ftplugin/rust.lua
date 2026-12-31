local map = require("core.utils").buf_cmd

map("<localleader>r", "RustLsp runnables", "Runnables")
map("<localleader>p", "RustLsp parentModule", "Parent module")
map("<localleader>s", "RustLsp ssr", "Structural search and replace")
map("<localleader>e", "RustLsp expandMacro", "Expand macro")
map("<localleader>c", "RustLsp codeAction", "Code action")
map("<localleader>d", "RustLsp debuggables", "Debuggables")
map("<localleader>E", "RustLsp explainError", "Explain error")

vim.api.nvim_create_autocmd("LspAttach", {
	buffer = 0,
	callback = function()
		map("K", "RustLsp hover actions", "Hover actions")
		map("J", "RustLsp joinLines", "Join lines")
	end,
})
