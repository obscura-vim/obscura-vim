vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.arcadia_lsp_disabled = vim.fs.root(vim.uv.cwd(), { ".arc", ".arcignore", ".arcadia.root" }) ~= nil

require("core")
require("plugins")
require("snippets")

if not pcall(vim.cmd.colorscheme, "koda-" .. vim.o.background) then
	vim.notify("koda is not installed yet; restart Neovim after vim.pack installs packages", vim.log.levels.WARN)
end
