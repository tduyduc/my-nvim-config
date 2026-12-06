-- TypeScript 7 native language server (`tsc --lsp --stdio`).
-- Prefers the project's own node_modules/.bin/tsc, falls back to a global `tsc`.
-- Attaches only when that tsc is 7+ (the only line with `--lsp`, see config/ts-native.lua).
-- Older projects get typescript-tools.lua instead, see plugins/typescript-tools.lua.
--
-- Virtual spec: nothing to install, it only runs `init`. Set `enabled = false` to turn it off.
return {
  {
    name = "tsc-lsp",
    dir = vim.fn.stdpath("config"), -- lazy needs a source, virtual keeps it out of the rtp
    virtual = true,
    enabled = true,
    init = function()
      vim.lsp.config("tsc", {
        cmd = function(dispatchers, config)
          local cmd = require("config.ts-native").tsc_bin((config or {}).root_dir) or "tsc"
          return vim.lsp.rpc.start({ cmd, "--lsp", "--stdio" }, dispatchers)
        end,
        -- VS Code style settings read by the native server. typescript-tools' own settings
        -- (complete_function_calls, expose_as_code_action, jsx_close_tag) have no equivalent here.
        settings = {
          typescript = {
            preferences = { quoteStyle = "single" },
          },
          javascript = {
            preferences = { quoteStyle = "single" },
          },
        },
        filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
        root_dir = function(bufnr, on_dir)
          local root_markers = { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" }
          root_markers = vim.fn.has("nvim-0.11.3") == 1 and { root_markers, { ".git" } }
            or vim.list_extend(root_markers, { ".git" })
          local root = vim.fs.root(bufnr, root_markers) or vim.fn.getcwd()
          -- Only attach when the project's tsc is 7+. Older projects use typescript-tools.
          if require("config.ts-native").is_native(root) then
            on_dir(root)
          end
        end,
      })

      vim.lsp.enable("tsc")
    end,
  },
}
