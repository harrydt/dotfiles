local map = require("core.utils").buf_cmd

require("which-key").add({
	{ "<localleader>t", group = "test", buffer = true },
	{ "<localleader>ta", group = "add", buffer = true },
	{ "<localleader>T", group = "tags", buffer = true },
	{ "<localleader>b", group = "binaries", buffer = true },
	{ "<localleader>f", group = "fill", buffer = true },
})

map("<localleader>tf", "GoTestFunc", "Test function")
map("<localleader>ts", "GoTestFunc -s", "Select test function")
map("<localleader>tF", "GoTestFile", "Test file")
map("<localleader>tp", "GoTestPkg", "Test package")
map("<localleader>taf", "GoAddTest [-parallel]", "Add function test")
map("<localleader>tae", "GoAddExpTest [-parallel]", "Add exported function tests")
map("<localleader>taa", "GoAddAllTest [-parallel]", "Add all tests")
map("<localleader>Ta", "GoAddTag", "Add tag")
map("<localleader>Tr", "GoRemoveTag", "Remove tag")
map("<localleader>c", "GoCmt", "Add comment")
map("<localleader>bi", "GoInstallBinaries", "Install binaries")
map("<localleader>bu", "GoUpdateBinaries", "Update binaries")
map("<localleader>fs", "GoFillStruct", "Fill struct")
map("<localleader>fS", "GoFillSwitch", "Fill switch")
map("<localleader>fe", "GoIfErr", "Add if err")
map("<localleader>fp", "GoFixPlurals", "Fix plurals")
