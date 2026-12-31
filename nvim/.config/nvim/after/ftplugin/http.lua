local function map(mode, key, command, desc)
	vim.keymap.set(mode, "<localleader>" .. key, "<cmd>" .. command .. "<CR>", { buffer = true, silent = true, desc = desc })
end

map("n", "r", "HttpieRun", "Run request")
map("n", "n", "HttpieNew", "New collection")
map("n", "s", "HttpieSave", "Save to collection")
map("v", "i", "HttpieImport", "Import HTTPie command")
map("n", "e", "HttpieExport", "Export HTTPie command")
