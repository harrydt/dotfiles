local M = {
	"nvimdev/galaxyline.nvim",
	event = "BufWinEnter",
}

function M.config()
	local palette = require("catppuccin.palettes").get_palette()
	local colors = {
		bg = palette.mantle,
		fg = palette.text,
		fg_alt = palette.subtext0,
		red = palette.red,
		green = palette.green,
		blue = palette.blue,
		cyan = palette.teal,
		yellow = palette.yellow,
		orange = palette.peach,
		magenta = palette.mauve,
	}
	local icons = require("core").icons

	local gl = require("galaxyline")
	local condition = require("galaxyline.condition")

	local gls = gl.section

	local is_not_dashboard = function()
		return not vim.tbl_contains({ "dashboard", "alpha", "snacks_dashboard" }, vim.bo.filetype)
	end

	local diagnostic_count = function(severity)
		local count = #vim.diagnostic.get(0, { severity = severity })
		return count > 0 and (count .. " ") or ""
	end

	local lsp_client_name = function()
		local clients = vim.lsp.get_clients({ bufnr = 0 })
		if next(clients) ~= nil then
			return " " .. clients[1].name
		end
		return " " .. vim.bo.filetype
	end

	local mini_icons = require("mini.icons")

	local file_icon = function()
		local name = vim.fn.expand("%:t")
		if name == "" then
			return ""
		end
		local icon = mini_icons.get("file", name)
		return icon and (icon .. " ") or ""
	end

	local file_icon_color = function()
		local _, hl = mini_icons.get("file", vim.fn.expand("%:t"))
		if hl then
			local spec = vim.api.nvim_get_hl(0, { name = hl, link = false })
			return spec.fg and string.format("#%06x", spec.fg) or colors.fg
		end
		return colors.fg
	end

	-- Left side
	gls.left[1] = {
		RainbowLeft = {
			provider = function()
				return "▊ "
			end,
			highlight = { colors.blue, colors.bg },
		},
	}
	gls.left[2] = {
		ViMode = {
			provider = function()
				-- auto change color according the vim mode
				local mode_color = {
					n = colors.red,
					i = colors.green,
					v = colors.blue,
					V = colors.blue,
					["\22"] = colors.blue, -- visual block
					c = colors.magenta,
					no = colors.red,
					s = colors.orange,
					S = colors.orange,
					["\19"] = colors.orange, -- select block
					ic = colors.yellow,
					R = colors.magenta,
					Rv = colors.magenta,
					cv = colors.red,
					ce = colors.red,
					r = colors.cyan,
					rm = colors.cyan,
					["r?"] = colors.cyan,
					["!"] = colors.red,
					t = colors.red,
				}
				local mode = vim.fn.mode()
				local color = mode_color[mode] or colors.blue
				vim.api.nvim_command("hi GalaxyViMode guifg=" .. color)
				return "  "
			end,
			highlight = { colors.red, colors.bg, "bold" },
		},
	}
	gls.left[3] = {
		FileIcon = {
			provider = file_icon,
			condition = is_not_dashboard,
			highlight = { file_icon_color, colors.bg },
		},
	}
	gls.left[4] = {
		FileName = {
			provider = "FileName",
			condition = function()
				return condition.buffer_not_empty() and is_not_dashboard()
			end,
			highlight = { colors.fg, colors.bg, "bold" },
			separator = " ",
			separator_highlight = { colors.bg, colors.bg },
		},
	}
	gls.left[5] = {
		LineInfo = {
			provider = function()
				local line = vim.fn.line(".")
				local column = vim.fn.col(".")
				return string.format("%3d : %2d  ", line, column)
			end,
			condition = is_not_dashboard,
			highlight = { colors.fg_alt, colors.bg },
		},
	}
	gls.left[6] = {
		LinePercent = {
			provider = "LinePercent",
			condition = is_not_dashboard,
			highlight = { colors.fg_alt, colors.bg },
			separator = "  ",
			separator_highlight = { colors.bg, colors.bg },
		},
	}
	gls.left[7] = {
		DiagnosticError = {
			provider = function()
				return diagnostic_count(vim.diagnostic.severity.ERROR)
			end,
			condition = is_not_dashboard,
			icon = icons.diagnostics.Error,
			highlight = { colors.red, colors.bg },
		},
	}
	gls.left[8] = {
		DiagnosticWarn = {
			provider = function()
				return diagnostic_count(vim.diagnostic.severity.WARN)
			end,
			condition = is_not_dashboard,
			icon = icons.diagnostics.Warn,
			highlight = { colors.orange, colors.bg },
		},
	}
	gls.left[9] = {
		DiagnosticInfo = {
			provider = function()
				return diagnostic_count(vim.diagnostic.severity.INFO)
			end,
			condition = is_not_dashboard,
			icon = icons.diagnostics.Info,
			highlight = { colors.blue, colors.bg },
		},
	}

	-- Right side
	gls.right[1] = {
		FileFormat = {
			provider = "FileFormat",
			condition = function()
				return condition.hide_in_width() and is_not_dashboard()
			end,
			highlight = { colors.fg, colors.bg },
			separator = "  ",
			separator_highlight = { colors.bg, colors.bg },
		},
	}
	gls.right[2] = {
		FileEncode = {
			provider = "FileEncode",
			condition = function()
				return condition.hide_in_width() and is_not_dashboard()
			end,
			highlight = { colors.fg, colors.bg },
			separator = " ",
			separator_highlight = { colors.bg, colors.bg },
		},
	}
	gls.right[3] = {
		ShowLspClientOrFileType = {
			provider = lsp_client_name,
			condition = function()
				local tbl = { dashboard = true, [""] = true }
				if tbl[vim.bo.filetype] then
					return false
				end
				return true
			end,
			highlight = { colors.blue, colors.bg },
			separator = "  ",
			separator_highlight = { colors.bg, colors.bg },
		},
	}
	gls.right[4] = {
		GitIcon = {
			provider = function()
				return "  "
			end,
			condition = function()
				return condition.check_git_workspace()
			end,
			highlight = { colors.red, colors.bg },
			separator = " ",
			separator_highlight = { colors.bg, colors.bg },
		},
	}
	gls.right[5] = {
		GitBranch = {
			provider = "GitBranch",
			condition = function()
				return condition.check_git_workspace()
			end,
			highlight = { colors.green, colors.bg, "bold" },
		},
	}
	gls.right[6] = {
		DiffSeparator = {
			provider = function()
				return "   "
			end,
			condition = is_not_dashboard,
			highlight = { colors.bg, colors.bg },
		},
	}
	gls.right[7] = {
		DiffAdd = {
			provider = "DiffAdd",
			condition = function()
				return condition.hide_in_width() and is_not_dashboard()
			end,
			icon = icons.git.added,
			highlight = { colors.green, colors.bg },
		},
	}
	gls.right[8] = {
		DiffModified = {
			provider = "DiffModified",
			condition = function()
				return condition.hide_in_width() and is_not_dashboard()
			end,
			icon = icons.git.modified,
			highlight = { colors.orange, colors.bg },
		},
	}
	gls.right[9] = {
		DiffRemove = {
			provider = "DiffRemove",
			condition = function()
				return condition.hide_in_width() and is_not_dashboard()
			end,
			icon = icons.git.removed,
			highlight = { colors.red, colors.bg },
		},
	}

	gls.right[10] = {
		RainbowRight = {
			provider = function()
				return " ▊"
			end,
			highlight = { colors.blue, colors.bg },
		},
	}

	require("galaxyline").load_galaxyline()
end

return M
