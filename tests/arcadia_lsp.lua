local root = vim.fn.getcwd()
local temp = vim.fn.tempname()
vim.fn.mkdir(temp, "p")

for _, name in ipairs({ "core", "plugins", "snippets" }) do
	package.loaded[name] = {}
end
vim.cmd.colorscheme = function() end

local function check(path, expected)
	vim.fn.mkdir(path, "p")
	vim.cmd.cd(path)
	dofile(root .. "/init.lua")
	assert(vim.g.arcadia_lsp_disabled == expected, path)
end

check(temp .. "/plain", false)
for _, marker in ipairs({ ".arc", ".arcignore", ".arcadia.root" }) do
	local mount = temp .. "/mount-" .. marker
	vim.fn.mkdir(mount, "p")
	vim.fn.writefile({}, mount .. "/" .. marker)
	check(mount .. "/nested/project", marker == ".arcadia.root")
end

local mount = temp .. "/symlink-mount"
vim.fn.mkdir(mount .. "/nested", "p")
vim.fn.mkdir(temp .. "/store", "p")
assert(vim.uv.fs_symlink(temp .. "/store", mount .. "/.arc"))
check(mount .. "/nested", false)
vim.fn.writefile({}, mount .. "/.arcadia.root")
check(mount .. "/nested", true)

package.preload["blink.cmp"] = function()
	error("LSP setup must not load completion capabilities in Arcadia")
end
package.preload["jdtls"] = function()
	error("Java LSP must not load in Arcadia")
end
vim.lsp.enable = function()
	error("LSP must not be enabled in Arcadia")
end
vim.lsp.start = function()
	error("LSP must not start in Arcadia")
end
assert(next(dofile(root .. "/lua/plugins/configs/lspconfig.lua")) == nil)
package.preload["conform"] = function()
	return {
		setup = function() end,
		format = function() error("Automatic formatting must not run in Arcadia") end,
	}
end
dofile(root .. "/lua/plugins/configs/conform.lua")
dofile(root .. "/ftplugin/java.lua")
assert(package.loaded["jdtls"] == nil)
assert(#vim.api.nvim_get_autocmds({ event = "BufReadPost" }) == 0)

check(temp .. "/plain", false)
vim.cmd.cd(root)
vim.fn.delete(temp, "rf")
print("Arcadia LSP tests passed")
