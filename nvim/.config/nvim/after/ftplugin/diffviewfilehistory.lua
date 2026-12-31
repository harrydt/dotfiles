local utils = require("core.utils")
local opts = { silent = true, buffer = true }

utils.map("n", "q", "<cmd>DiffviewClose<CR>", opts)
