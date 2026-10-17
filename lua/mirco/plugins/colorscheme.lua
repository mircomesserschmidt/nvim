return {
  "folke/tokyonight.nvim",
  lazy = false,
  priority = 1000,
  config = function()
    -- setup() has to run before :colorscheme, otherwise these options are ignored
    require("tokyonight").setup({
      style = "night", -- The theme comes in three styles, `storm`, `moon`, a darker variant `night` and `day`
      transparent = true, -- Enable this to disable setting the background color
      terminal_colors = true, -- Configure the colors used when opening a `:terminal` in Neovim
      styles = {
        comments = { italic = false },
        keywords = { italic = false },
        sidebars = "dark", -- style for sidebars
        floats = "dark", -- style for floating windows
      },
    })
    vim.cmd("colorscheme tokyonight")
  end
}
