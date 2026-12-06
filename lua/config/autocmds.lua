-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")
--
-- <leader>co: organize imports through the LSP code action, so it doesn't depend on a specific server plugin.
-- Python asks for Ruff's own kind, so Pyright's organizer is not offered and the result matches `ruff check --select I`.
local organize_imports_kinds = {
  javascript = "source.organizeImports",
  javascriptreact = "source.organizeImports",
  typescript = "source.organizeImports",
  typescriptreact = "source.organizeImports",
  python = "source.organizeImports.ruff",
}

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("organize_imports_keymap", { clear = true }),
  pattern = vim.tbl_keys(organize_imports_kinds),
  callback = function(event)
    vim.keymap.set("n", "<leader>co", function()
      vim.lsp.buf.code_action({ context = { only = { organize_imports_kinds[event.match] } }, apply = true })
    end, { buffer = event.buf, desc = "Organize Imports" })
  end,
})
