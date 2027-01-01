-- Markdown, và crates.nvim cho Cargo.toml

-- Markdown: render ngay trong buffer. Công thức LaTeX đi qua scripts/utftex-md.sh: utftex không biết
-- \land, \gcd, \xrightarrow... nên gọi thẳng thì plugin báo ConvertersFailed. Config nvim là symlink vào
-- repo dotfiles, nên script nằm cách hai cấp trên thư mục đã resolve; không thấy script thì plugin dùng
-- utftex rồi latex2text như mặc định.
local repo = vim.fs.dirname(vim.fs.dirname(vim.fn.resolve(vim.fn.stdpath "config")))
require("render-markdown").setup {
  file_types = { "markdown" },
  completions = { lsp = { enabled = true } },
  latex = { converter = { vim.fs.joinpath(repo, "scripts", "utftex-md.sh"), "utftex", "latex2text" } },
}

-- Markdown: preview trên trình duyệt (KaTeX, mermaid); bước build nằm trong hook PackChanged (plugins.lua)
vim.g.mkdp_filetypes = { "markdown" }
vim.g.mkdp_auto_close = 0

-- Version / feature completion và code action trong Cargo.toml
require("crates").setup {
  lsp = { enabled = true, actions = true, completion = true, hover = true },
}
