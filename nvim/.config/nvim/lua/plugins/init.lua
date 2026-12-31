return {
	{
		"tpope/vim-fugitive",
		dependencies = {
			"tpope/vim-rhubarb",
		},
	},
	{
		"lewis6991/gitsigns.nvim",
		opts = {
			on_attach = function(buf)
				local gs = require("gitsigns")
				local function map(lhs, rhs, desc, mode)
					vim.keymap.set(mode or "n", lhs, rhs, { buffer = buf, silent = true, desc = desc })
				end

				map("]h", function() gs.nav_hunk("next") end, "Next hunk")
				map("[h", function() gs.nav_hunk("prev") end, "Previous hunk")
				map("<leader>ghs", gs.stage_hunk, "Stage hunk")
				map("<leader>ghr", gs.reset_hunk, "Reset hunk")
				map("<leader>ghs", function()
					gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
				end, "Stage selection", "x")
				map("<leader>ghr", function()
					gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
				end, "Reset selection", "x")
				map("<leader>ghp", gs.preview_hunk_inline, "Preview hunk inline")
				map("<leader>ghb", gs.blame_line, "Blame line")
				map("<leader>ghS", gs.stage_buffer, "Stage buffer")
				map("<leader>ghR", gs.reset_buffer, "Reset buffer")
				map("<leader>ghd", gs.diffthis, "Diff buffer")
				map("ih", gs.select_hunk, "Hunk", { "o", "x" })
			end,
		},
	},
	{ "NvChad/nvim-colorizer.lua", config = true },
	{ "windwp/nvim-autopairs", config = true }, -- See `config` under https://github.com/folke/lazy.nvim#-plugin-spec
	{ "kevinhwang91/nvim-bqf" },
	{ "sindrets/winshift.nvim" },
	{ "christoomey/vim-tmux-navigator" }, -- <C-hjkl> across nvim splits and tmux panes
	{
		"chentoast/marks.nvim",
		event = "VeryLazy",
		opts = {},
	},
	{
		"shortcuts/no-neck-pain.nvim",
		version = "*",
		config = function()
			require("no-neck-pain").setup({
				width = 150,
				-- Avoid mapping conflicts
				mappings = {},
			})
		end,
	},
	{
		"kylechui/nvim-surround",
		version = "^3.0.0", -- Use for stability; omit to use `main` branch for the latest features
		event = "VeryLazy",
		config = function()
			require("nvim-surround").setup({})
		end,
	},
	{
		"mikesmithgh/kitty-scrollback.nvim",
		enabled = true,
		lazy = true,
		cmd = {
			"KittyScrollbackGenerateKittens",
			"KittyScrollbackCheckHealth",
			"KittyScrollbackGenerateCommandLineEditing",
		},
		event = { "User KittyScrollbackLaunch" },
		-- version = '*', -- latest stable version, may have breaking changes if major version changed
		-- version = '^6.0.0', -- pin major version, include fixes and features that do not have breaking changes
		config = function()
			require("kitty-scrollback").setup()
		end,
	},
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,
		---@type snacks.Config
		opts = {
			bigfile = {},
			input = {},
			picker = { ui_select = true },
			indent = {},
			scope = {},
		},
		init = function()
			vim.api.nvim_create_autocmd("FileType", {
				pattern = {
					"help", "alpha", "dashboard", "neo-tree", "Trouble", "trouble", "lazy", "mason", "notify", "lazyterm",
				},
				callback = function(ev)
					vim.b[ev.buf].snacks_indent = false
					vim.b[ev.buf].snacks_scope = false
				end,
			})
		end,
	},
	{
		"harrydt/httpie.nvim",
		config = function()
			require("httpie").setup()
		end,
	},
}
