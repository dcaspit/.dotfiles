local M = {
  filetype = {
    javascript = {
      function()
        return {
          exe = "prettier",
          args = {
            "--stdin-filepath",
            vim.api.nvim_buf_get_name(0),
          },
          stdin = true,
        }
      end
    },
    typescript = {
      function()
        return {
          exe = "prettier",
          args = {
            "--stdin-filepath",
            vim.api.nvim_buf_get_name(0),
          },
          stdin = true,
        }
      end
    },
    ["*"] = {
      require("formatter.filetypes.any").remove_trailing_whitespace
    }
  }
}

-- Disable auto-formatting to prevent shell errors
-- Use :Format command manually when needed

return M