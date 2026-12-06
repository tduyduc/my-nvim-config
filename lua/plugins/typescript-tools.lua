return {
  {
    "pmizio/typescript-tools.nvim",
    dependencies = { "nvim-lua/plenary.nvim", "neovim/nvim-lspconfig" },
    config = function()
      require("typescript-tools").setup({
        -- Needs tsserver.js, which TypeScript 7 removed. Skip projects handled by plugins/tsc-lsp.lua.
        root_dir = function(bufnr, on_dir)
          local root = require("typescript-tools.utils").get_root_dir(bufnr)
          if not require("config.ts-native").is_native(root) then
            on_dir(root)
          end
        end,
        settings = {
          complete_function_calls = false,
          expose_as_code_action = "all",
          jsx_close_tag = {
            enable = false,
            filetypes = { "javascriptreact", "typescript", "typescriptreact" },
          },
        },
      })
    end,
  },
}
