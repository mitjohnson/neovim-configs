---
--- Configuration for the native TypeScript language server (tsc --lsp, TypeScript 7+).
--- Provides LSP support for TypeScript and JavaScript files.
---
return {
  'neovim/nvim-lspconfig',
  opts = {
    tsc = {},
  },
}
