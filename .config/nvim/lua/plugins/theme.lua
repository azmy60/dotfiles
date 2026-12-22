return {
  {
    "folke/tokyonight.nvim",
    priority = 1000,
    config = function()
      require("tokyonight").setup({
        style = "night",
        light_style = "day",
        transparent = true,
      });
      vim.cmd.colorscheme("tokyonight");
    end,
  },
  {
    'itchyny/lightline.vim',
    init = function()
      vim.opt.showmode = false
      vim.g.lighline = {
        colorscheme = "one",
      }
    end,
  },
}
