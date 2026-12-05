vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.arcadia_lsp_disabled = vim.fs.root(vim.uv.cwd(), { ".arc", ".arcignore", ".arcadia.root" }) ~= nil

require("core")
require("plugins")
require("snippets")

vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("PustotaTransparent", { clear = true }),
	pattern = "pustota",
	callback = function()
		for _, group in ipairs({
			"Normal", "NormalNC", "NormalFloat", "FloatBorder", "FloatTitle", "SignColumn",
			"FoldColumn", "EndOfBuffer", "LineNr", "CursorLine", "CursorLineNr", "MsgArea",
			"WinSeparator", "StatusLine", "StatusLineNC", "TabLineFill", "Pmenu",
			"NvimTreeNormal", "NvimTreeNormalNC", "NvimTreeEndOfBuffer", "NvimTreeSignColumn",
		}) do
			local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
			hl.bg, hl.ctermbg, hl.reverse = nil, nil, nil
			vim.api.nvim_set_hl(0, group, hl)
		end
	end,
})

vim.cmd.colorscheme("pustota")
