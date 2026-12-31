return {
	"folke/which-key.nvim",
	opts = {
		plugins = { spelling = true },
		spec = {
			{ "<leader>b", group = "buffers" },
			{ "<leader>c", group = "code" },
			{ "<leader>cd", group = "diagnostic" },
			{ "<leader>cl", group = "lsp" },
			{ "<leader>f", group = "find" },
			{ "<leader>g", group = "git" },
			{ "<leader>gd", group = "diffview" },
			{ "<leader>gh", group = "hunks", mode = { "n", "x" } },
			{ "<leader>h", group = "httpie" },
			{ "<leader>l", group = "llm" },
			{ "<leader>o", group = "org" },
			{ "<leader>p", group = "plugins" },
			{ "<leader>q", group = "quit/sessions" },
			{ "<leader>s", group = "search" },
			{ "<leader>t", group = "test" },
			{ "<leader>w", group = "windows" },
		},
	},
	init = function()
		vim.api.nvim_create_autocmd("User", {
			pattern = { "DiffviewViewOpened", "DiffviewDiffBufRead", "DiffviewDiffBufWinEnter" },
			callback = function()
				for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
					require("which-key").add({
						{ "<localleader>c", group = "Conflict", buffer = vim.api.nvim_win_get_buf(win) },
					})
				end
			end,
		})
	end,
}
