require("nvchad.configs.lspconfig").defaults()

local servers = { "html", "cssls" }
vim.lsp.enable(servers)

-- Node.js/TypeScript LSP configuration
local config = require("nvchad.configs.lspconfig")
local on_attach = config.on_attach
local capabilities = config.capabilities
local lspconfig = require("lspconfig")

local function organize_imports()
  local params = {
    command = "_typescript.organizeImports",
    arguments = {vim.api.nvim_buf_get_name(0)},
  }
  vim.lsp.buf.execute_command(params)
end

lspconfig.ts_ls.setup {
  on_attach = on_attach,
  capabilities = capabilities,
  init_options = {
    preferences = {
      disableSuggestions = true,
    }
  },
  commands = {
    OrganizeImports = {
      organize_imports,
      description = "Organize Imports",
    }
  }
}

-- Swift LSP configuration
lspconfig.sourcekit.setup {
  on_attach = on_attach,
  capabilities = capabilities,
  filetypes = { "swift" },
  cmd = {
    "/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/sourcekit-lsp"
  },
  root_dir = function(filename)
    return vim.fs.dirname(vim.fs.find('.xcodeproj', { path = filename, upward = true })[1])
      or vim.fs.dirname(vim.fs.find('Package.swift', { path = filename, upward = true })[1])
      or vim.fs.dirname(filename)
  end,
  -- Set environment variables for sourcekit-lsp
  cmd_env = {
    PATH = vim.env.PATH,
    SOURCEKIT_TOOLCHAIN_PATH = "/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain",
    SOURCEKIT_SDK_PATH = "/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.1.sdk",
  },
}

-- read :h vim.lsp.config for changing options of lsp servers
