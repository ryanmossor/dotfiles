vim.pack.add({
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/seblyng/roslyn.nvim",
})

require("mason").setup({
	registries = {
		"github:Crashdummyy/mason-registry", -- needed for Roslyn
		"github:mason-org/mason-registry",
	},
})

-- Names must be Mason package names, not LSP names as used below for LSP config
local ensure_installed = {
	"bash-language-server",
	"bicep-lsp",
	"gopls",
	"json-lsp",
	"lua-language-server",
	"powershell-editor-services",
	"roslyn",
	-- "tailwindcss-language-server",
	"tree-sitter-cli",
	"typescript-language-server",
}

require("mason-registry").refresh(function()
	for _, name in ipairs(ensure_installed) do
		local pkg = require("mason-registry").get_package(name)
		if not pkg:is_installed() then
			pkg:install()
		end
	end
end)

vim.lsp.config["*"] = {
	capabilities = require("blink.cmp").get_lsp_capabilities(),
}

-- LSP names: https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md
vim.lsp.config("bashls", {})
vim.lsp.config("bicep", {
	cmd = {
		"dotnet",
		vim.fs.normalize(
			vim.fn.stdpath("data") .. "/mason/packages/bicep-lsp/extension/bicepLanguageServer/Bicep.LangServer.dll"
		),
	},
})
vim.lsp.config("gopls", {
	settings = {
		gopls = {
			hints = {
				rangeVariableTypes = true,
				parameterNames = true,
				constantValues = true,
				assignVariableTypes = true,
				compositeLiteralFields = true,
				compositeLiteralTypes = true,
				functionTypeParameters = true,
			},
		},
	},
})
vim.lsp.config("jsonls", {})
vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			hint = { enable = true },

			diagnostics = {
				globals = { "vim" },
			},
		},
	},
})
vim.lsp.config("powershell_es", {
	bundle_path = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "packages", "powershell-editor-services"),
})
vim.lsp.config("roslyn", {})
vim.lsp.config("ts_ls", {
	settings = {
		typescript = {
			inlayHints = {
				includeInlayParameterNameHints = "all",
				includeInlayFunctionParameterTypeHints = true,
				includeInlayVariableTypeHints = true,
				includeInlayPropertyDeclarationTypeHints = true,
				includeInlayFunctionLikeReturnTypeHints = true,
				includeInlayEnumMemberValueHints = true,
			},
		},
		javascript = {
			inlayHints = {
				includeInlayParameterNameHints = "all",
				includeInlayFunctionParameterTypeHints = true,
				includeInlayVariableTypeHints = true,
				includeInlayPropertyDeclarationTypeHints = true,
				includeInlayFunctionLikeReturnTypeHints = true,
				includeInlayEnumMemberValueHints = true,
			},
		},
	},
})

vim.cmd([[ autocmd BufNewFile,BufRead *.bicep set filetype=bicep ]])

vim.lsp.enable({
	"bashls",
	"bicep",
	"gopls",
	"jsonls",
	"lua_ls",
	"powershell_es",
	"roslyn",
	"ts_ls",
})

local lsp_on_attach = function()
	vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
	vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { desc = "Go to declaration" })
	-- vim.keymap.set("n", "gr", vim.lsp.buf.references, { desc = "Go to references" })
	vim.keymap.set("n", "gi", vim.lsp.buf.implementation, { desc = "Go to implementation" })

	vim.keymap.set("n", "<leader>r", vim.lsp.buf.rename, { desc = "Rename symbol" })
	vim.keymap.set({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "Code actions" })

	vim.keymap.set("n", "K", vim.lsp.buf.hover, { desc = "Hover" })
	vim.keymap.set("i", "<C-h>", vim.lsp.buf.signature_help, { desc = "Show function signature help" })

	vim.keymap.set(
		"n",
		"gs",
		"<C-w>v<cmd>lua vim.lsp.buf.definition()<CR>zz",
		{ desc = "Go to definition in vertical split" }
	)

	vim.keymap.set("n", "<leader>th", function()
		vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
		vim.notify(vim.lsp.inlay_hint.is_enabled() and "Inlay hints enabled" or "Inlay hints disabled")
	end, { desc = "Toggle inlay hints" })

	-- Disable built-in LSP ref keymaps to prevent gr from being slow; pcall swallows error
	pcall(vim.keymap.del, { "n", "x" }, "gra")
	pcall(vim.keymap.del, "n", "gri")
	pcall(vim.keymap.del, "n", "grn")
	pcall(vim.keymap.del, "n", "grr")
	pcall(vim.keymap.del, "n", "grt")
	pcall(vim.keymap.del, "n", "grx")
end

local augroup = vim.api.nvim_create_augroup("UserConfig", { clear = false })
vim.api.nvim_create_autocmd("LspAttach", { group = augroup, callback = lsp_on_attach })

local diagnostic_signs = {
	Error = "",
	Warn = "",
	Hint = "",
	Info = "",
}

vim.diagnostic.config({
	virtual_text = { prefix = "●", spacing = 2 },
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = diagnostic_signs.Error,
			[vim.diagnostic.severity.WARN] = diagnostic_signs.Warn,
			[vim.diagnostic.severity.INFO] = diagnostic_signs.Info,
			[vim.diagnostic.severity.HINT] = diagnostic_signs.Hint,
		},
	},
	underline = true,
	update_in_insert = false,
	severity_sort = true,
	float = {
		border = "rounded",
		source = "always",
		header = "",
		prefix = "",
		focusable = true,
		style = "minimal",
	},
})

vim.keymap.set("n", "<leader>K", vim.diagnostic.open_float, { desc = "Show line diagnostics" })
vim.keymap.set("n", "<leader>yd", function()
	local diagnostics = vim.diagnostic.get(0, {
		lnum = vim.api.nvim_win_get_cursor(0)[1] - 1,
	})

	if vim.tbl_isempty(diagnostics) then
		vim.notify("No diagnostics on current line", vim.log.levels.INFO)
		return
	end

	local messages = vim.iter(diagnostics)
		:map(function(d)
			return string.format("[%s] %s", vim.diagnostic.severity[d.severity], d.message)
		end)
		:totable()

	vim.fn.setreg("+", table.concat(messages, "\n\n"))
	vim.notify("Diagnostics copied to clipboard")
end, { desc = "Yank line diagnostics" })

vim.api.nvim_create_user_command("LspInfo", "checkhealth vim.lsp", { desc = "Show LSP Info" })

vim.api.nvim_create_user_command("LspLog", function()
	local state_path = vim.fn.stdpath("state")
	local log_path = vim.fs.joinpath(state_path, "lsp.log")

	vim.cmd(string.format("tabedit %s | normal! G^", log_path))
end, { desc = "Show LSP log" })

vim.api.nvim_create_user_command("LspRestart", "lsp restart", { desc = "Restart LSP" })
