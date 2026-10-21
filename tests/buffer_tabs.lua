vim.opt.rtp:prepend(vim.fn.getcwd())
local tabs = require("core.buffer_tabs")
tabs.setup()
local function buffer(name)
	local id = vim.api.nvim_create_buf(true, false)
	vim.api.nvim_buf_set_name(id, name)
	return id
end
local first = buffer("/tmp/first/main.go")
local second = buffer("/tmp/second/main.go")
local special = buffer("/tmp/100%.go")
vim.api.nvim_set_current_buf(second)
vim.api.nvim_buf_set_lines(second, 0, -1, false, { "changed" })
local rendered = vim.api.nvim_eval_statusline(tabs.render(), { maxwidth = 240 }).str
assert(rendered:find("first/main.go", 1, true))
assert(rendered:find("second/main.go +", 1, true))
assert(rendered:find("100%.go", 1, true))
assert(tabs.render():find("%#TabLineSel#%<%" .. second .. "@", 1, true))
assert(vim.o.laststatus == 3)
tabs.select(first, 1, "l")
assert(vim.api.nvim_get_current_buf() == first)
vim.api.nvim_buf_delete(special, { force = true })
assert(not tabs.render():find("100", 1, true))
vim.bo[second].buftype = "nofile"
assert(not tabs.render():find("second/main.go", 1, true))
vim.bo[second].buftype = ""
for _, id in ipairs(vim.api.nvim_list_bufs()) do
	if id ~= first and id ~= second then
		vim.bo[id].buflisted = false
	end
end
local scratch = vim.api.nvim_create_buf(true, true)
vim.api.nvim_set_current_buf(first)
tabs.cycle(1)
assert(vim.api.nvim_get_current_buf() == second)
tabs.cycle(1)
assert(vim.api.nvim_get_current_buf() == first)
tabs.cycle(-1)
assert(vim.api.nvim_get_current_buf() == second)
assert(vim.bo[second].modified)
vim.cmd.vsplit()
local tree_win = vim.api.nvim_get_current_win()
vim.api.nvim_win_set_buf(tree_win, scratch)
tabs.cycle(-1)
assert(vim.api.nvim_get_current_buf() == first)
assert(vim.api.nvim_win_get_buf(tree_win) == scratch)
print("Buffer tabs tests passed")
