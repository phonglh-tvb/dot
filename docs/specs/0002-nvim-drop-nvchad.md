# 0002: Bỏ hẳn NvChad khỏi Neovim

- **Trạng thái:** đã làm
- **Ngày:** 2026-12-31
- **PR:** (xem [CHANGELOG.md](../../CHANGELOG.md), mục 2026-12-31)
- **Liên quan:** [docs/neovim.md](../neovim.md), `config/nvim/lua/plugins.lua`, `config/nvim/lua/configs/{theme,statusline,term}.lua`

## Bối cảnh

Cấu hình đã là Neovim 0.12 thuần (`vim.pack`, LSP và completion gốc), nhưng phần giao diện vẫn là 5 plugin của hệ NvChad chạy độc lập: `nvchad/base46` (theme, biên dịch highlight ra cache), `nvchad/ui` (statusline, tabufline, terminal, theme picker, cheatsheet, colorify), `nvzone/volt`, `nvzone/menu`, `nvzone/minty` (thư viện cho `ui`). Đổi lại là: một bước build theme trong hook `PackChanged`, thư mục cache `~/.local/share/nvim/base46`, highlight do base46 đè lên `rose-pine` nên không đổi theo `background`, và nhiều chỗ trong cấu hình gọi thẳng `nvchad.*`.

Yêu cầu: bỏ hẳn NvChad. Đi cùng việc đưa iTerm và tmux theo chế độ sáng / tối của hệ thống: nvim cũng phải sáng khi terminal sáng, điều mà theme do base46 biên dịch cố định ở bản tối không làm được.

## Mục tiêu

- Không còn plugin hay `require` nào của NvChad; `grep -ri 'nvchad\|base46\|nvconfig'` trong `config/nvim` không ra gì ngoài lời giải thích.
- Giữ phím và cảm giác dùng: mọi phím đang dùng còn nguyên, trừ hai phím gắn chặt với NvChad (xem Đánh đổi).
- Nền tự theo `background` của terminal (sáng → Rose Pine Dawn, tối → Rose Pine Main).

Ngoài phạm vi: đổi theme khác, thêm plugin thanh buffer, cấu hình iTerm (nằm ngoài repo).

## Thiết kế

| Trước (NvChad) | Sau |
|---|---|
| `base46` biên dịch theme `rosepine` đè lên plugin `rose-pine` | Chỉ plugin `rose-pine/neovim`, `variant = "auto"` (`lua/configs/theme.lua`). Neovim tự đặt `background` theo màu nền terminal; đổi `background` thì Neovim nạp lại colorscheme |
| statusline `nvchad.stl` | `lua/configs/statusline.lua`: `vim.o.statusline` gọi một hàm Lua; chế độ, file, nhánh git và thay đổi (biến buffer của gitsigns), lỗi (`vim.diagnostic.status()`), tên LSP, vị trí. Màu nối vào nhóm có sẵn của theme (`PmenuSel`, `DiffAdd`, `Visual`...) nên không có mã hex |
| tabufline (thanh buffer ở trên) + `nvchad.tabufline` | Bỏ thanh; `<Tab>` / `<S-Tab>` là `:bnext` / `:bprevious`; `<leader>x` đóng buffer mà giữ cửa sổ (chuyển sang buffer khác trước rồi mới xoá, buffer đang sửa dở thì giữ lại) |
| `nvchad.term` (`<leader>h` `<leader>v`, `<A-h>` `<A-v>` `<A-i>`) | `lua/configs/term.lua`: `new` và `toggle` theo id, cùng tỉ lệ kích thước cũ; tắt là ẩn cửa sổ, shell giữ nguyên; shell đã thoát thì lần bật sau tạo mới |
| `nvchad.lsp.diagnostic_config` | `vim.diagnostic.config` viết thẳng trong `lspconfig.lua`, cùng biểu tượng và viền |
| `nvchad.lsp.renamer` (`<leader>ra`) | `vim.lsp.buf.rename` |
| `nvchad.themes` (`<leader>th`) | `:Telescope colorscheme enable_preview=true` |
| `nvchad.icons.devicons` | `nvim-web-devicons` mặc định |
| colorify (ô màu hex / tailwind) | Đã có `nvim-highlight-colors` (`configs/reading.lua`); `vim.lsp.document_color` vẫn tắt để không hiện đôi |
| `lua/chadrc.lua`, `vim.g.base46_cache`, hook build theme | Xoá. Lockfile bỏ 5 mục. `after/lsp/lua_ls.lua` bỏ thư viện `nvchad_types` |
| `showtabline = 2` | Bỏ dòng (mặc định 1: chỉ hiện khi có nhiều tab page) |

## Phương án đã cân nhắc

- **Giữ `nvchad/ui`, chỉ bỏ base46:** không được, `ui` đọc highlight và cấu hình từ base46.
- **Dùng plugin statusline (lualine, mini.statusline) và thanh buffer (bufferline, barbar):** thêm phụ thuộc để thay thứ gọn trong ~60 dòng Lua. AGENTS.md ưu tiên bản gốc của Neovim; thanh buffer là thứ duy nhất thật sự mất đi, thêm lại được bằng một plugin nếu thấy thiếu.
- **Giữ `<leader>pt` (picker terminal ẩn):** cần tự dựng picker; ba phím `<A-h>` `<A-v>` `<A-i>` đã đủ để bật lại đúng terminal.

## Đánh đổi và đường lui

- Mất: thanh buffer ở trên cùng, `<leader>ch` (bảng tra NvChad; which-key `<leader>wK` thay), `<leader>pt`, theme picker nhiều theme (chỉ còn các colorscheme đang cài).
- Màu một số chỗ có thể lệch nhẹ so với bản base46 (biểu tượng file, nhóm highlight do `rose-pine` tự định nghĩa).
- Đường lui: `git revert` commit; máy đã dọn 5 plugin thì lần mở sau `vim.pack` cài lại từ lockfile cũ.
- `vim.pack` không tự xoá plugin đã bỏ khỏi danh sách: năm thư mục cũ và `~/.local/share/nvim/base46` còn trên đĩa tới khi người dùng xoá (hỏi trước, vì là xoá dưới `~`).

## Kiểm chứng

Trong `NVIM_APPNAME=nvim-test` (config là symlink tới worktree, plugin sao từ máy thật, bỏ 5 plugin NvChad):

- Khởi động headless không lỗi mới; `vim.g.colors_name == "rose-pine"`; `package.loaded` không có `nvchad`, `nvconfig`, `base46`.
- `:set background=light` cho `Normal.bg = #faf4ed`, `dark` cho `#191724`; `Comment` vẫn nghiêng; mọi nhóm highlight của telescope, nvim-tree, gitsigns, which-key, indent-blankline, render-markdown, statusline có mặt.
- `nvim_eval_statusline` ra thanh đúng, có nhánh git khi mở file trong repo.
- Phím còn đủ (`<Tab>`, `<S-Tab>`, `<leader>x`, `<leader>th`, `<leader>h`, `<leader>v`, `<A-h>`, `<A-v>`, `<A-i>`), `<leader>ch` và `<leader>pt` đã bỏ. `configs.term`: `new` thêm cửa sổ, `toggle` ẩn rồi hiện lại. `<leader>x`: chuyển buffer, buffer cuối thành buffer trống mà cửa sổ còn, buffer sửa dở được giữ.
- Dump `vim.lsp.config` của 19 server trước / sau rồi `diff`: chỉ khác thư viện `nvchad_types` của `lua_ls`.
- `stylua --check config/nvim`; `:checkhealth vim.deprecated` không có cảnh báo mới (còn một cảnh báo `vim.F.if_nil` của `plenary.nvim`, có sẵn từ trước).

## Câu hỏi mở

- Có muốn một thanh buffer lại không (nếu có thì chọn plugin nào)?
