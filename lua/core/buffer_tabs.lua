local M = {}

local function file_buffers()
	return vim.tbl_filter(function(bufnr)
		return vim.bo[bufnr].buflisted and vim.bo[bufnr].buftype == ""
	end, vim.api.nvim_list_bufs())
end

function M.cycle(direction)
	local buffers = file_buffers()
	if #buffers == 0 then
		return
	end
	if vim.bo.buftype ~= "" then
		for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
			if vim.bo[vim.api.nvim_win_get_buf(win)].buftype == "" then
				vim.api.nvim_set_current_win(win)
				break
			end
		end
		if vim.bo.buftype ~= "" then
			return
		end
	end
	local current = vim.api.nvim_get_current_buf()
	for index, bufnr in ipairs(buffers) do
		if bufnr == current then
			vim.api.nvim_set_current_buf(buffers[(index - 1 + direction) % #buffers + 1])
			return
		end
	end
	vim.api.nvim_set_current_buf(direction > 0 and buffers[1] or buffers[#buffers])
end

function M.close()
	local current = vim.api.nvim_get_current_buf()
	if vim.bo[current].buftype ~= "" then
		return
	end
	if vim.bo[current].modified then
		vim.notify("Save changes before closing the buffer", vim.log.levels.WARN)
		return
	end
	local buffers = file_buffers()
	local replacement
	for index, buf in ipairs(buffers) do
		if buf == current then
			replacement = buffers[index + 1] or buffers[index - 1]
			break
		end
	end
	replacement = replacement or vim.api.nvim_create_buf(true, false)
	for _, win in ipairs(vim.fn.win_findbuf(current)) do
		vim.api.nvim_win_set_buf(win, replacement)
	end
	if vim.api.nvim_buf_is_valid(current) and vim.bo[current].buflisted then
		vim.cmd.bdelete(current)
	end
end

function M.select(bufnr, _, button)
	if button == "l" and vim.api.nvim_buf_is_valid(bufnr) then
		vim.api.nvim_set_current_buf(bufnr)
	end
end

function M.render()
	local current = vim.api.nvim_get_current_buf()
	local buffers = {}
	local counts = {}
	for _, bufnr in ipairs(file_buffers()) do
		if vim.bo[bufnr].buflisted and vim.bo[bufnr].buftype == "" then
			local path = vim.api.nvim_buf_get_name(bufnr)
			local name = path == "" and "[No Name]" or vim.fn.fnamemodify(path, ":t")
			table.insert(buffers, { id = bufnr, path = path, name = name })
			counts[name] = (counts[name] or 0) + 1
		end
	end
	local parts = {}
	for _, buffer in ipairs(buffers) do
		local name = buffer.name
		if counts[name] > 1 then
			name = buffer.path == "" and name .. " #" .. buffer.id or vim.fn.fnamemodify(buffer.path, ":~:.")
		end
		name = name:gsub("[\r\n\t]", " "):gsub("%%", "%%%%")
		local active = buffer.id == current
		table.insert(parts, active and "%#TabLineSel#%<" or "%#TabLine#")
		table.insert(parts, "%" .. buffer.id .. "@v:lua.BufferTabsSelect@ " .. name)
		table.insert(parts, vim.bo[buffer.id].modified and " + " or " ")
		table.insert(parts, "%T%#TabLineFill# ")
	end
	return table.concat(parts) .. "%#TabLineFill#%="
end

function M.setup()
	_G.BufferTabsSelect = M.select
	vim.o.laststatus = 3
	vim.o.statusline = "%!v:lua.require'core.buffer_tabs'.render()"
	local group = vim.api.nvim_create_augroup("BufferTabs", { clear = true })
	vim.api.nvim_create_autocmd({ "BufAdd", "BufDelete", "BufEnter", "BufFilePost", "BufModifiedSet" }, {
		group = group,
		callback = function()
			vim.schedule(function()
				vim.cmd.redrawstatus()
			end)
		end,
	})
end

return M
