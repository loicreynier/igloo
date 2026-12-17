---@type vim.lsp.Config
return {
  cmd = { "taplo", "lsp", "stdio" },
  filetypes = { "toml" },
  root_markers = { ".taplo.toml", "taplo.toml", ".git" },
  on_init = {
    vim.deprecate("taplo", "tombi", "0.1", "igloo.nvim", false),
  },
}
