local map = require("core.utils").buf_cmd

map("<localleader>r", "HttpieRun", "Run request")
map("<localleader>n", "HttpieNew", "New collection")
map("<localleader>s", "HttpieSave", "Save to collection")
map("<localleader>i", "HttpieImport", "Import HTTPie command", "v")
map("<localleader>e", "HttpieExport", "Export HTTPie command")
