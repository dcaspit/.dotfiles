require("nvchad.configs.lspconfig").defaults()

local servers = { "html", "cssls" }
vim.lsp.enable(servers)

-- Node.js/TypeScript LSP configuration
local config = require("nvchad.configs.lspconfig")
local on_attach = config.on_attach
local capabilities = config.capabilities

local function organize_imports()
  local params = {
    command = "_typescript.organizeImports",
    arguments = {vim.api.nvim_buf_get_name(0)},
  }
  vim.lsp.buf.execute_command(params)
end

vim.lsp.config("ts_ls", {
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
})

vim.lsp.config("yamlls", {
  settings = {
    yaml = {
      schemas = {
        -- Example: Mapping Kubernetes schemas to specific files
        ["kubernetes"] = "*.yaml",
        ["http://schemastore.org"] = ".github/workflows/*",
        ["http://schemastore.org"] = ".github/action.{yml,yaml}",
      },
      format = { enable = true }, -- Enable built-in formatting
      validate = true,
      completion = true,
    },
  },
})

vim.lsp.config("basedpyright", {
  settings = {
    basedpyright = {
      analysis = {
        typeCheckingMode = "standard", -- or "all" for stricter checks
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
        -- Disable Pyright's linting to let Ruff handle it
        ignore = { '*' },
      },
    },
  },
})

vim.lsp.config("ruff", {
   on_attach = function(client, _)
    -- Disable hover in favor of BasedPyright
    client.server_capabilities.hoverProvider = false
  end,
})

vim.lsp.enable("ts_ls")
vim.lsp.enable("yamlls")
vim.lsp.enable("basedpyright")
vim.lsp.enable("ruff")
-- read :h vim.lsp.config for changing options of lsp servers
