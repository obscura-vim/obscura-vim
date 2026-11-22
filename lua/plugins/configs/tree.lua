local api = require("nvim-tree.api")
local arcadia = vim.g.arcadia_lsp_disabled == true

require("nvim-tree").setup({
	disable_netrw = true,
	hijack_netrw = true,
	prefer_startup_root = true,
	sync_root_with_cwd = false,
	update_focused_file = { enable = false },
	view = { side = "right", width = "25%", signcolumn = "no" },
	renderer = {
		add_trailing = true,
		group_empty = false,
		special_files = {},
		icons = {
			show = {
				file = false,
				folder = false,
				folder_arrow = true,
				git = false,
				modified = false,
				diagnostics = false,
				bookmarks = false,
			},
			glyphs = { folder = { arrow_closed = "▸", arrow_open = "▾" } },
		},
	},
	git = { enable = not arcadia },
	diagnostics = { enable = false },
	filesystem_watchers = { enable = not arcadia },
	filters = { git_ignored = false, custom = arcadia and { "^junk$", "^build$", "^node_modules$", "^vendor$" } or {} },
	actions = {
		change_dir = { enable = false, restrict_above_cwd = arcadia },
		open_file = { quit_on_open = false, resize_window = false },
	},
	on_attach = function(bufnr)
		api.map.on_attach.default(bufnr)
		vim.keymap.del("n", "<C-k>", { buffer = bufnr })
		local function map(key, action, description)
			vim.keymap.set("n", key, action, { buffer = bufnr, silent = true, nowait = true, desc = description })
		end
		map("<C-e>", api.tree.toggle, "Toggle file explorer")
		map("l", api.node.open.edit, "Open file or directory")
		map("h", api.node.navigate.parent_close, "Close directory")
		map("R", api.fs.rename, "Rename")
		map("D", api.fs.remove, "Delete")
		map("d", api.fs.create, "Create file or directory")
		map("<C-r>", api.tree.reload, "Refresh tree")
		if arcadia then
			for _, key in ipairs({ "E", "S", "U", "-", "<C-]>", "<2-RightMouse>" }) do
				vim.keymap.del("n", key, { buffer = bufnr })
			end
		end
	end,
})

vim.api.nvim_create_autocmd("QuitPre", {
	group = vim.api.nvim_create_augroup("TreeCloseOnQuit", { clear = true }),
	callback = function()
		local current = vim.api.nvim_get_current_win()
		if vim.bo.filetype == "NvimTree" then
			return
		end
		local trees = {}
		for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
			if win ~= current then
				if vim.bo[vim.api.nvim_win_get_buf(win)].filetype ~= "NvimTree" then
					return
				end
				table.insert(trees, win)
			end
		end
		for _, win in ipairs(trees) do
			vim.api.nvim_win_close(win, false)
		end
	end,
})
