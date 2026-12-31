-- Theme Rose Pine. variant = "auto" đi theo 'background', mà Neovim tự đặt theo màu nền của terminal:
-- terminal sáng thì "dawn", tối thì "main", nên nvim cùng sáng / tối với iTerm và hệ thống. Đổi tay bằng
-- :set background=light | dark (Neovim nạp lại colorscheme khi 'background' đổi).
require("rose-pine").setup {
  variant = "auto",
  dark_variant = "main",
}

vim.cmd.colorscheme "rose-pine"
