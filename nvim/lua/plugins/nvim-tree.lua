return {
  "nvim-tree/nvim-tree.lua",
  opts = {
    update_focused_file = {
      enable = true,
      update_root = false,
    },
  },
  init = function()
    vim.api.nvim_create_autocmd("VimEnter", {
      callback = function()
        require("nvim-tree.api").tree.open()
      end,
    })
  end,
}
