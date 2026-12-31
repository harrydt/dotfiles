local utils = require("core.utils")

vim.g.mapleader = " "
vim.g.maplocalleader = ","

local function map(lhs, rhs, desc)
	vim.keymap.set("n", lhs, rhs, { silent = true, desc = desc })
end

map("<Esc>", "<cmd>nohlsearch<CR>", "Clear search highlight")
map("<F2>", "<cmd>Neotree reveal toggle<CR>", "Toggle file tree")
map("<F3>", "<cmd>AerialToggle!<CR>", "Toggle outline")
map("Q", "<Nop>", "Disable Q")
map("s", "<cmd>HopChar2AC<CR>", "Hop forward")
map("S", "<cmd>HopChar2BC<CR>", "Hop backward")
map("zR", function() require("ufo").openAllFolds() end, "Open all folds")
map("zM", function() require("ufo").closeAllFolds() end, "Close all folds")
map("-", "<cmd>Oil<CR>", "Open parent directory")

-- Start a new undo chunk after punctuation.
for _, char in ipairs({ ",", ".", "!", "?" }) do
	vim.keymap.set("i", char, char .. "<C-G>u", { silent = true })
end
vim.keymap.set("t", "<Esc>", "<C-\\><C-n>", { desc = "Leave terminal mode" })

vim.api.nvim_create_user_command("Q", "qa", {})
vim.api.nvim_create_user_command("W", "wa", {})

-- LSP
vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(ev)
		local function lsp(lhs, rhs, desc, mode)
			vim.keymap.set(mode or "n", lhs, rhs, { buffer = ev.buf, silent = true, desc = desc })
		end

		local function diagnostic(count, severity)
			return function()
				vim.diagnostic.jump({ count = count, severity = severity })
			end
		end

		lsp("<leader>cdl", vim.diagnostic.open_float, "Line diagnostics")
		lsp("<leader>cli", "<cmd>checkhealth vim.lsp<CR>", "LSP health")
		lsp("gd", function()
			require("telescope.builtin").lsp_definitions({ reuse_win = true })
		end, "Go to definition")
		lsp("grr", "<cmd>Telescope lsp_references<CR>", "References")
		lsp("gD", vim.lsp.buf.declaration, "Go to declaration")
		lsp("gi", function()
			require("telescope.builtin").lsp_implementations({ reuse_win = true })
		end, "Go to implementation")
		lsp("gy", function()
			require("telescope.builtin").lsp_type_definitions({ reuse_win = true })
		end, "Go to type definition")
		lsp("K", function()
			vim.lsp.buf.hover({ border = "rounded" })
		end, "Hover")
		lsp("gK", vim.lsp.buf.signature_help, "Signature help")
		lsp("]g", diagnostic(1), "Next diagnostic")
		lsp("[g", diagnostic(-1), "Previous diagnostic")
		lsp("]e", diagnostic(1, vim.diagnostic.severity.ERROR), "Next error")
		lsp("[e", diagnostic(-1, vim.diagnostic.severity.ERROR), "Previous error")
		lsp("]w", diagnostic(1, vim.diagnostic.severity.WARN), "Next warning")
		lsp("[w", diagnostic(-1, vim.diagnostic.severity.WARN), "Previous warning")
		lsp("<leader>ca", vim.lsp.buf.code_action, "Code action", { "n", "v" })
		lsp("<leader>cA", function()
			vim.lsp.buf.code_action({ context = { only = { "source" }, diagnostics = {} } })
		end, "Source action")
		lsp("<leader>cr", vim.lsp.buf.rename, "Rename")
		lsp("<leader>ch", function()
			local filter = { bufnr = ev.buf }
			vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
		end, "Toggle inlay hints")
	end,
})

-- Agent context
local context = require("core.context")
map("<leader>lf", context.copy(context.file), "Copy file path")
map("<leader>ll", context.copy(context.line), "Copy file and line")
map("<leader>ld", context.copy(context.diagnostics), "Copy buffer diagnostics")
vim.keymap.set("x", "<leader>ls", context.copy(context.selection), { desc = "Copy selection with file reference" })
map("<leader>lF", context.send(context.file), "Paste file path into Pi")
map("<leader>lL", context.send(context.line), "Paste file and line into Pi")
map("<leader>lD", context.send(context.diagnostics), "Paste buffer diagnostics into Pi")
vim.keymap.set("x", "<leader>lS", context.send(context.selection), { desc = "Paste selection into Pi" })
map("<leader>lr", context.review, "Review worktree changes")

-- Buffers and diagnostics
map("<leader>`", "<cmd>e #<CR>", "Switch buffer")
map("<leader>bc", "<cmd>bufdo bwipeout<CR>", "Close all buffers")
map("<leader>bb", "<cmd>e #<CR>", "Switch to other buffer")
map("<leader>bd", "<cmd>enew<bar>bd #<CR>", "Delete current buffer")
map("<leader>cdd", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", "Document diagnostics")
map("<leader>cdw", "<cmd>Trouble diagnostics toggle<CR>", "Workspace diagnostics")
map("<leader>cdt", function()
	local expanded = vim.diagnostic.config().virtual_lines
	vim.diagnostic.config({
		virtual_lines = not expanded,
		virtual_text = expanded and { source = "if_many" } or false,
	})
end, "Toggle diagnostic lines")

-- Plugins
map("<leader>ps", "<cmd>Lazy sync<CR>", "Sync plugins")
map("<leader>pS", "<cmd>Lazy home<CR>", "Plugin status")
map("<leader>pr", "<cmd>Lazy restore<CR>", "Restore plugins")
map("<leader>pc", "<cmd>Lazy clean<CR>", "Clean plugins")

-- Find and search
map("<leader><space>", "<cmd>Telescope find_files<CR>", "Find file")
map("<leader>.", "<cmd>Telescope file_browser<CR>", "Browse files")
map("<leader>,", "<cmd>Telescope buffers show_all_buffers=true<CR>", "Find buffer")
map("<leader>/", "<cmd>Telescope live_grep<CR>", "Grep")
map("<leader>:", "<cmd>Telescope command_history<CR>", "Command history")
map("<leader>ff", "<cmd>Telescope find_files<CR>", "Find files")
map("<leader>fr", "<cmd>Telescope oldfiles<CR>", "Recently opened files")
map("<leader>ft", "<cmd>Telescope help_tags<CR>", "Help tags")
map("<leader>fs", "<cmd>Telescope persisted<CR>", "Sessions")
map("<leader>sb", function()
	require("telescope.builtin").live_grep({ grep_open_files = true })
end, "Grep open buffers")
map("<leader>sg", "<cmd>Telescope grep_string<CR>", "Grep word under cursor")
map("<leader>sh", "<cmd>Telescope command_history<CR>", "Command history")
map("<leader>ss", "<cmd>Telescope lsp_document_symbols<CR>", "Document symbols")
map("<leader>sm", "<cmd>Telescope marks<CR>", "Jump to mark")
map("<leader>sq", "<cmd>Telescope quickfix<CR>", "Search quickfix list")

-- Tests
map("<leader>tt", function() require("neotest").run.run() end, "Run nearest test")
map("<leader>tf", function() require("neotest").run.run(vim.fn.expand("%")) end, "Run tests in file")
map("<leader>to", function() require("neotest").output.open({ enter = true }) end, "Test output")
map("<leader>tO", function() require("neotest").output_panel.toggle() end, "Toggle test output panel")
map("<leader>ts", function() require("neotest").summary.toggle() end, "Test summary")
map("<leader>tl", function() require("neotest").run.run_last() end, "Rerun last test")
map("<leader>tS", function() require("neotest").run.stop() end, "Stop test")

-- Keep native tag navigation outside the configured Neotest languages.
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "go", "rust" },
	callback = function(ev)
		vim.keymap.set("n", "]t", function()
			require("neotest").jump.next({ status = "failed" })
		end, { buffer = ev.buf, desc = "Next failed test" })
		vim.keymap.set("n", "[t", function()
			require("neotest").jump.prev({ status = "failed" })
		end, { buffer = ev.buf, desc = "Previous failed test" })
	end,
})

-- Windows
map("<C-Up>", "<cmd>resize +2<CR>", "Increase height")
map("<C-Down>", "<cmd>resize -2<CR>", "Decrease height")
map("<C-Right>", "<cmd>vertical resize -2<CR>", "Decrease width")
map("<C-Left>", "<cmd>vertical resize +2<CR>", "Increase width")
map("<leader>ww", "<C-W>p", "Other window")
map("<leader>wd", "<C-W>c", "Delete window")
map("<leader>ws", "<C-W>s", "Split window below")
map("<leader>wv", "<C-W>v", "Split window right")
map("<leader>wH", "<C-W>5<", "Decrease width")
map("<leader>wJ", "<cmd>resize +5<CR>", "Increase height")
map("<leader>wL", "<C-W>5>", "Increase width")
map("<leader>wK", "<cmd>resize -5<CR>", "Decrease height")
map("<leader>w=", "<C-W>=", "Balance windows")
map("<leader>wm", "<cmd>WinShift<CR>", "Move windows")
map("<leader>wS", "<cmd>WinShift swap<CR>", "Swap windows")
map("<leader>wc", "<cmd>NoNeckPain<CR>", "Center window")

-- Git
map("<leader>go", "<cmd>Neogit<CR>", "Open Neogit")
map("<leader>gdo", "<cmd>DiffviewToggle<CR>", "Toggle Diffview")
map("<leader>gdc", "<cmd>DiffviewClose<CR>", "Close Diffview")
map("<leader>gdf", "<cmd>DiffviewFileHistory<CR>", "Repository history")
map("<leader>gdh", "<cmd>DiffviewFileHistory %<CR>", "File history")
map("<leader>gdw", "<cmd>DiffviewOpen<CR>", "Review working tree and index")
map("<leader>gds", "<cmd>DiffviewOpen --cached<CR>", "Review staged changes")
map("<leader>gdm", function()
	local base = utils.default_branch_ref()
	if base then vim.cmd.DiffviewOpen(base .. "...HEAD") end
end, "Review branch since merge base")
map("<leader>gdM", function()
	local base = utils.default_branch_ref()
	if base then vim.cmd.DiffviewOpen("HEAD.." .. base) end
end, "Compare HEAD to default branch")
map("<leader>gp", "<cmd>G pull<CR>", "Pull")
map("<leader>gs", "<cmd>Telescope git_status<CR>", "Status")
map("<leader>gb", "<cmd>Git blame<CR>", "Blame")
map("<leader>gB", "<cmd>Telescope git_branches<CR>", "Branches")
map("<leader>gl", "<cmd>Telescope git_commits<CR>", "Log")
map("<leader>gc", "<cmd>Telescope git_bcommits<CR>", "Buffer commits")
map("<leader>gr", "<cmd>.GBrowse<CR>", "Open line in GitHub")
map("<leader>gR", "<cmd>GBrowse<CR>", "Open file in GitHub")
map("<leader>ga", "<cmd>AdvancedGitSearch<CR>", "Advanced Git search")

if vim.wo.diff then
	map("<localleader>1", "<cmd>diffget LOCAL<CR>", "Get LOCAL")
	map("<localleader>2", "<cmd>diffget BASE<CR>", "Get BASE")
	map("<localleader>3", "<cmd>diffget REMOTE<CR>", "Get REMOTE")
end

map("<leader>ho", "<cmd>HttpieOpen<CR>", "Open collection")
map("<leader>hn", "<cmd>HttpieNew<CR>", "New collection")
map("<leader>hc", "<cmd>HttpieClose<CR>", "Close HTTP buffer")
map("<leader>ow", "<cmd>Neorg workspace main<CR>", "Workspace")
map("<leader>or", "<cmd>Neorg return<CR>", "Return")
map("<leader>qq", "<cmd>q<CR>", "Quit window")
map("<leader>qa", "<cmd>qa<CR>", "Quit all")
