local lint = require('lint')

lint.linters_by_ft = {
  javascript = {"eslint"},
  typescript = {"eslint"},
}

vim.api.nvim_create_autocmd({ "BufWritePost", "BufEnter" }, {
  callback = function()
    local filetype = vim.bo.filetype
    if filetype == "javascript" or filetype == "typescript" then
      -- Check if eslint config exists in project
      local eslint_configs = {".eslintrc", ".eslintrc.json", ".eslintrc.js", "eslint.config.js"}
      local has_eslint_config = false
      for _, config in ipairs(eslint_configs) do
        if vim.fn.filereadable(config) == 1 then
          has_eslint_config = true
          break
        end
      end
      
      if has_eslint_config then
        pcall(lint.try_lint)
      end
    end
  end,
})