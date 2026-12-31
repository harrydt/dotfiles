local function map(key, command, desc)
	vim.keymap.set("n", key, "<cmd>" .. command .. "<CR>", { buffer = true, silent = true, desc = desc })
end

require("which-key").add({
	{ "<localleader>f", group = "find", buffer = true },
	{ "<localleader>l", group = "link", buffer = true },
	{ "<localleader>j", group = "journal", buffer = true },
})

map("<localleader><localleader>", "Telescope neorg find_norg_files", "Find file")
map("<localleader>/", 'Telescope live_grep search_dirs={"~/Dropbox/neorg"}', "Grep")
map("<localleader>i", "Neorg index", "Index")
map("<F3>", "Neorg toc", "Table of contents")
map("<localleader>ff", "Telescope neorg find_norg_files", "Norg files")
map("<localleader>fl", "Telescope neorg find_linkable", "Linkables")
map("<localleader>fh", "Telescope neorg search_headings", "Headings")
map("<localleader>ll", "Telescope neorg insert_link", "Insert link")
map("<localleader>lf", "Telescope neorg insert_file_link", "Insert file link")
map("<localleader>jt", "Neorg journal today", "Today")
map("<localleader>jo", "Neorg journal", "Other")
