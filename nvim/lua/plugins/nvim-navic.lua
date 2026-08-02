return {
  "SmiteshP/nvim-navic",
  dependencies = { "neovim/nvim-lspconfig" },
  config = function()
    local navic = require("nvim-navic")

    -- アイコンや区切り文字の見た目をカスタマイズ（任意）
    navic.setup({
      lsp = { auto_attach = true }, -- これを入れるとLSP起動時に自動連携されます
      highlight = true,
      separator = " > ",
    })

    -- Winbar（画面上部）にパンくずリストを表示
    vim.o.winbar = "%{%v:lua.require'nvim-navic'.get_location()%}"
  end,
}
