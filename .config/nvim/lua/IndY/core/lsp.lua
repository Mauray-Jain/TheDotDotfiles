-- Setup LSP
-- local lspconfig = require 'lspconfig'

vim.lsp.config("*", {
	capabilities = require('blink.cmp').get_lsp_capabilities({}),
})

vim.lsp.config("elixirls", {
	cmd = { vim.fn.expand("~/.lsp/elixir/language_server.sh") },
})
vim.lsp.config("jsonls", require("IndY.core.lsp-server.jsonls"))
vim.lsp.config("lua_ls", require("IndY.core.lsp-server.lua_ls"))
vim.lsp.config("pyright", {
	settings = { python = { pythonPath = vim.fn.exepath("python") } },
})
vim.lsp.config("ts_ls", { init_options = { lint = true } })

vim.lsp.enable({
	-- "arduino_language_server",
	-- "ccls",
	"clangd",
	"cssls",
	-- "denols",
	"elixirls",
	"gopls",
	-- "hls",
	-- "html",
	"jsonls",
	"lua_ls",
	-- "ocamllsp",
	"rust_analyzer",
	"pyright",
	-- "tailwindcss",
	"ts_ls",
	"zls",
})

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("lspstuff", { clear = true }),
	callback = function (ev)
		local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
		local bufnr = ev.buf

		local opts = { buffer = bufnr }
		vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, opts)
		vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
		vim.keymap.set('n', '<leader>lgs', vim.diagnostic.setloclist, opts)
		vim.keymap.set('n', '<leader>lso', function() require('fzf-lua').lsp_document_symbols() end, opts)

		-- Set autocommands conditional on server_capabilities
		if client:supports_method("textDocument/documentHighlight") then
			local lsphl = vim.api.nvim_create_augroup("LspAutocmds", { clear = false })
			vim.api.nvim_clear_autocmds({ group = lsphl, buffer = bufnr })
			vim.api.nvim_create_autocmd("CursorHold", {
				group = lsphl,
				desc = "Highlight the word",
				buffer = bufnr,
				callback = vim.lsp.buf.document_highlight
			})
			vim.api.nvim_create_autocmd("CursorMoved", {
				group = lsphl,
				desc = "Clear all references",
				buffer = bufnr,
				callback = vim.lsp.buf.clear_references
			})
		end

		require "lsp_signature".on_attach({
			bind = true,
			fix_pos = true,
			floating_window = false,
			hint_enable = true,
			hint_prefix = "● ",
			hint_scheme = "DiagnosticSignInfo",
		}, bufnr)
	end
})

vim.api.nvim_create_user_command("Format", function() vim.lsp.buf.format() end, {})

-- Vim Diagnostics Setup
vim.diagnostic.config({
	virtual_text = false,
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = ' ',
			[vim.diagnostic.severity.WARN] = ' ',
			[vim.diagnostic.severity.HINT] = ' ',
			[vim.diagnostic.severity.INFO] = ' ',
		},
		texthl = {
			[vim.diagnostic.severity.ERROR] = 'DiagnosticSignError',
			[vim.diagnostic.severity.WARN] = 'DiagnosticSignWarn',
			[vim.diagnostic.severity.HINT] = 'DiagnosticSignHint',
			[vim.diagnostic.severity.INFO] = 'DiagnosticSignInfo',
		},
		numhl = {
			[vim.diagnostic.severity.ERROR] = 'DiagnosticSignError',
			[vim.diagnostic.severity.WARN] = 'DiagnosticSignWarn',
			[vim.diagnostic.severity.HINT] = 'DiagnosticSignHint',
			[vim.diagnostic.severity.INFO] = 'DiagnosticSignInfo',
		},
	},
	-- underline = true,
	update_in_insert = true,
	severity_sort = true,
	float = {
		-- focusable = false,
		border = "rounded",
		source = true,
		-- style = "minimal",
		-- header = "",
		-- prefix = "",
	},
})

-- local signs = { Error = " ", Warn = " ", Hint = " ", Info = " " }
-- for type, icon in pairs(signs) do
-- 	local hl = "DiagnosticSign" .. type
-- 	vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = hl })
-- end

-- Have borders when doing things
-- vim.lsp.handlers["textDocument/hover"] = vim.lsp.with(vim.lsp.handlers.hover, {
-- 	border = "rounded",
-- })
-- vim.lsp.handlers["textDocument/signatureHelp"] = vim.lsp.with(vim.lsp.handlers.signature_help, {
-- 	border = "rounded",
-- })
-- local orig_util_open_floating_preview = vim.lsp.util.open_floating_preview
-- function vim.lsp.util.open_floating_preview(contents, syntax, options, ...)
-- 	options = options or {}
-- 	options.border = options.border or "rounded"
-- 	return orig_util_open_floating_preview(contents, syntax, options, ...)
-- end
