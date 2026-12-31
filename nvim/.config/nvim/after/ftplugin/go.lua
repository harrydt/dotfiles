local function map(key, command, desc)
	vim.keymap.set("n", "<localleader>" .. key, "<cmd>" .. command .. "<CR>", { buffer = true, silent = true, desc = desc })
end

require("which-key").add({
	{ "<localleader>t", group = "test", buffer = true },
	{ "<localleader>ta", group = "add", buffer = true },
	{ "<localleader>T", group = "tags", buffer = true },
	{ "<localleader>b", group = "binaries", buffer = true },
	{ "<localleader>f", group = "fill", buffer = true },
})

map("tf", "GoTestFunc", "Test function")
map("ts", "GoTestFunc -s", "Select test function")
map("tF", "GoTestFile", "Test file")
map("tp", "GoTestPkg", "Test package")
map("taf", "GoAddTest [-parallel]", "Add function test")
map("tae", "GoAddExpTest [-parallel]", "Add exported function tests")
map("taa", "GoAddAllTest [-parallel]", "Add all tests")
map("Ta", "GoAddTag", "Add tag")
map("Tr", "GoRemoveTag", "Remove tag")
map("c", "GoCmt", "Add comment")
map("bi", "GoInstallBinaries", "Install binaries")
map("bu", "GoUpdateBinaries", "Update binaries")
map("fs", "GoFillStruct", "Fill struct")
map("fS", "GoFillSwitch", "Fill switch")
map("fe", "GoIfErr", "Add if err")
map("fp", "GoFixPlurals", "Fix plurals")
