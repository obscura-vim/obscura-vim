require("conform").setup({
	default_format_opts = { lsp_format = "fallback" },
	format_on_save = function(bufnr)
		if vim.bo[bufnr].buftype == "" then
			return { timeout_ms = 2000 }
		end
	end,
	formatters = {
		ruff = {
			command = "ruff",
			args = { "format", "--stdin-filename", "$FILENAME", "-" },
			stdin = true,
		},
		mbake = {
			command = "mbake",
			args = { "format", "$FILENAME" },
			stdin = false,
		},
		clang_format = {
			command = "clang-format",
			args = {
				"--style={BasedOnStyle: LLVM, IndentWidth: 4, AllowShortFunctionsOnASingleLine: None, MaxEmptyLinesToKeep: 1}",
				"--assume-filename", "$FILENAME",
			},
			stdin = true,
		},
		prettier_js = {
			command = "prettier",
			args = {
				"--stdin-filepath",
				"$FILENAME",
				"--tab-width",
				"4",
				"--use-tabs",
				"false",
			},
			stdin = true,
		},
	},
	formatters_by_ft = {
		lua = { "stylua" },
		python = { "ruff" },
		javascript = { "prettier_js" },
		typescript = { "prettier" },
		javascriptreact = { "prettier" },
		typescriptreact = { "prettier" },
		jsonc = { "prettier" },
		graphql = { "prettier" },
		less = { "prettier" },
		json = { "prettier" },
		yaml = { "prettier" },
		html = { "prettier" },
		css = { "prettier" },
		scss = { "prettier" },
		sh = { "shfmt" },
		zsh = { "beautysh" },
		rust = { "rustfmt" },
		go = { "gofmt" },
		toml = { "taplo" },
		tex = { "tex-fmt" },
		java = { "clang-format" },
		c = { "clang_format" },
		cpp = { "clang_format" },
		make = { "mbake" },
		markdown = { "prettier" },
		vue = { "prettier" },
	},
})
