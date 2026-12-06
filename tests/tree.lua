vim.opt.rtp:prepend(vim.fn.getcwd())
for _, path in ipairs(vim.fn.glob(vim.fn.stdpath("data") .. "/site/pack/*/opt/nvim-tree.lua", false, true)) do
	vim.opt.rtp:append(path)
end
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.arcadia_lsp_disabled = true
local temp = vim.fn.tempname()
vim.fn.mkdir(temp .. "/folder", "p")
vim.fn.mkdir(temp .. "/node_modules", "p")
vim.fn.writefile({ "hello" }, temp .. "/folder/file.txt")
vim.cmd.cd(temp)
vim.g.nvim_startup_cwd = vim.uv.cwd()
local warnings = {}
vim.notify = function(message)
	table.insert(warnings, message)
end
require("core.mappings")
local focus_tree = vim.fn.maparg("<C-e>", "n", false, true).callback
require("plugins.configs.tree")
local api = require("nvim-tree.api")
focus_tree()
local function tree_window()
	for _, win in ipairs(vim.api.nvim_list_wins()) do
		if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "NvimTree" then
			return win
		end
	end
end
assert(vim.wait(1000, function()
	return tree_window() ~= nil
end))
local win = tree_window()
assert(vim.api.nvim_win_get_position(win)[2] > 0, "tree is not on the right")
assert(math.abs(vim.api.nvim_win_get_width(win) - math.floor(vim.o.columns / 4)) <= 1)
local lines = vim.api.nvim_buf_get_lines(vim.api.nvim_win_get_buf(win), 0, -1, false)
for index, line in ipairs(lines) do
	assert(not line:find("node_modules", 1, true))
	if line:find("folder", 1, true) then
		vim.api.nvim_win_set_cursor(win, { index, 0 })
	end
end
api.node.open.edit()
local before = vim.api.nvim_buf_get_lines(vim.api.nvim_win_get_buf(win), 0, -1, false)
assert(table.concat(before, "\n"):find("file.txt", 1, true))
local cursor = vim.api.nvim_win_get_cursor(win)
local mapping = vim.fn.maparg("<C-e>", "n", false, true)
assert(type(mapping.callback) == "function")
mapping.callback()
assert(not tree_window())
focus_tree()
assert(tree_window())
assert(vim.deep_equal(vim.api.nvim_win_get_cursor(tree_window()), cursor))
local after = vim.api.nvim_buf_get_lines(vim.api.nvim_win_get_buf(tree_window()), 0, -1, false)
assert(vim.deep_equal(before, after), "expanded directories were lost")
for index, line in ipairs(after) do
	if line:find("file.txt", 1, true) then
		vim.api.nvim_win_set_cursor(tree_window(), { index, 0 })
	end
end
api.node.open.edit()
assert(vim.api.nvim_buf_get_name(0):match("/folder/file%.txt$"))
assert(tree_window(), "opening a file closed the tree")
assert(vim.bo.filetype ~= "NvimTree")
local visible = tree_window()
focus_tree()
assert(vim.api.nvim_get_current_win() == visible)
api.tree.close()
assert(#warnings == 0, vim.inspect(warnings))
vim.fn.delete(temp, "rf")
print("Tree tests passed: right side, toggle, state, file opening")
