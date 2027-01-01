# Neovim

Cấu hình thuần Neovim 0.12, không dùng NvChad (bản distribution) hay lazy.nvim. Những gì Neovim đã có sẵn thì dùng bản gốc: `vim.pack` (quản lý plugin), `vim.lsp.config` / `vim.lsp.enable`, completion và snippet LSP (`vim.lsp.completion`, `vim.snippet`), `gc` để comment, treesitter highlight. Giao diện cũng không còn gì của NvChad ([spec 0002](specs/0002-nvim-drop-nvchad.md)): theme chọn bằng lệnh `theme` ([docs/themes.md](themes.md)), statusline và terminal tự viết bằng API gốc, không có thanh buffer.

File này nói cấu hình được dựng thế nào. Cách dùng hằng ngày (phím tắt, debug, quy trình C#) ở [config/nvim/README.md](../config/nvim/README.md).

## Bố cục

Trong `config/nvim/`:

```
init.lua                 vào cấu hình
lua/plugins.lua          danh sách plugin (vim.pack) + hook build
lua/options.lua          tuỳ chọn
lua/mappings.lua         phím tắt
lua/autocmds.lua         indent theo ngôn ngữ, viết tài liệu, Java
lua/configs/             lspconfig, conform, dap, jdtls, reading, rust, scaffold (:Scaffold), statusline, term, theme, tools (danh sách Mason), ui, writing
after/lsp/<tên>.lua      cấu hình riêng của từng LSP server (xem mục LSP bên dưới)
nvim-pack-lock.json      commit của từng plugin (đưa vào git)
README.md                cách dùng: phím tắt và quy trình làm việc
```

## Plugin và công cụ

- Plugin ghim bằng `nvim-pack-lock.json`: máy mới mở nvim (hoặc `./install.sh nvim`) là cài đúng commit.
- Cập nhật plugin: `:lua vim.pack.update()`, xem thay đổi, `:write` để chấp nhận, rồi commit lockfile. Hoàn lại: `git checkout HEAD -- nvim-pack-lock.json` rồi `:restart`.
- Công cụ (LSP, formatter, debug adapter) khai báo một chỗ trong `lua/configs/tools.lua`; `mason-tool-installer` tự cài những gói còn thiếu. Cài lại bằng tay: `:MasonToolsInstall`.
- Cài plugin bị ngắt giữa chừng: khởi động sau sẽ tự xoá thư mục hỏng và cài lại.
- Công thức LaTeX (`$...$`, `$$...$$`) trong Markdown được `render-markdown.nvim` vẽ ngay trong buffer, cần đủ hai thứ: parser treesitter `latex` (`lua/configs/treesitter.lua`) và `utftex` (`Brewfile`) để đổi LaTeX sang ký tự Unicode. Thiếu một trong hai thì công thức vẫn hiện nguyên mã nguồn và không có lỗi nào; `:checkhealth render-markdown` cho biết thứ nào thiếu. `utftex` còn không biết vài lệnh KaTeX vẫn hiểu (`\land`, `\lor`, `\gcd`, `\xrightarrow`, `\texttt`, `\bmod`...): công thức có chúng bị plugin ghi `ConvertersFailed` vào `~/.local/state/nvim/render-markdown.log` và hiện nguyên mã. Vì vậy plugin gọi `scripts/utftex-md.sh` (cấu hình ở `lua/configs/writing.lua`), script này chỉ đổi lệnh sang lệnh tương đương khi `utftex` báo lỗi, công thức `utftex` đã hiểu thì giữ nguyên. Thử tay: `printf '%s' 'p \land q' | scripts/utftex-md.sh`.
- Ba plugin cho việc đọc code, cấu hình ở `lua/configs/reading.lua`: `todo-comments.nvim` (nhãn trong comment, tìm bằng `:TodoTelescope`), `nvim-highlight-colors` (ô màu cạnh giá trị màu, kể cả class Tailwind), `gitlinker.nvim` (link GitHub của dòng đang đứng, cần Neovim 0.12). Phím ở [config/nvim/README.md](../config/nvim/README.md).

## Giao diện

- Theme (`lua/configs/theme.lua`): sáu theme cài sẵn (Rose Pine, Catppuccin, Tokyo Night, Gruvbox, Everforest, Kanagawa), cái đang dùng và chế độ sáng / tối lấy từ `~/.local/state/dot/theme` do lệnh `theme` ghi, xem [docs/themes.md](themes.md). Chưa chọn gì thì là Rose Pine theo `background`, mà Neovim tự đặt theo màu nền terminal nên nvim sáng / tối cùng iTerm và hệ thống. Đang mở mà lệnh `theme` đổi thì tự nạp lại. Đổi tay tạm: `:set background=light` hoặc `dark`; `Space th` chọn colorscheme khác.
- Statusline (`lua/configs/statusline.lua`): chế độ, file, nhánh git, lỗi, tên LSP, vị trí. Màu nối vào nhóm của theme, không có mã hex.
- Terminal (`lua/configs/term.lua`): `Space h` / `Space v` mở mới, `Alt-h` / `Alt-v` / `Alt-i` bật tắt (ngang, dọc, nổi).
- Không có thanh buffer: chuyển bằng `Tab` / `Shift-Tab`, xem danh sách bằng `Space fb`.

## LSP

- `lua/configs/lspconfig.lua` giữ phần dùng chung: danh sách server đưa cho `vim.lsp.enable`, cấu hình `"*"` (tắt semantic tokens), và `LspAttach` (completion gốc của Neovim, phím tắt, tắt `document_color` vì `nvim-highlight-colors` đã lo).
- Cấu hình riêng của từng server ở `after/lsp/<tên>.lua`, mỗi file `return` một bảng. Neovim nạp mọi `lsp/<tên>.lua` trên runtimepath và `after/` nạp sau cùng, nên bảng này merge **lên** dữ liệu `lsp/<tên>.lua` của nvim-lspconfig. Thêm server mới: thêm tên vào danh sách trong `lspconfig.lua`, cần sửa gì thì tạo thêm file trong `after/lsp/`.
- Hai file là định nghĩa trọn vẹn vì nvim-lspconfig không có: `after/lsp/roslyn.lua` (nvim-lspconfig chỉ có `roslyn_ls`, không hỗ trợ Razor; server do roslyn.nvim tự bật, không qua `vim.lsp.enable`) và `after/lsp/odoo_ls.lua`.
- Sửa `after/lsp/` xong, cách chắc nhất để biết không đổi hành vi: dump `vim.lsp.config[<tên>]` của mọi server ra file trước và sau rồi `diff` (xem bảng Kiểm chứng trong [AGENTS.md](../AGENTS.md)).

## C / C++

- LSP là `clangd` (Mason). Nó đọc `compile_commands.json` ở gốc dự án hoặc trong `build/`, hoặc `compile_flags.txt`; clangd của Mason tự tìm SDK macOS nên header hệ thống không cần cấu hình thêm. Format bằng `clang-format` (Mason) qua conform cho cả `c` lẫn `cpp`.
- Debug bằng `codelldb` (Mason) qua nvim-dap; adapter khai ở `lua/configs/dap.lua`, giống hệt bản rustaceanvim tự dựng. rustaceanvim chỉ đặt `dap.adapters.codelldb` khi chưa có ai đặt, nên Rust dùng chung adapter này. Bộ chọn file chạy được bỏ qua `.git/` (hook mẫu có quyền chạy), `CMakeFiles/` và `*.dSYM/`.
- Repo không cài CMake, Ninja hay LSP cho `CMakeLists.txt` để máy nhẹ.

## C# / .NET

- LSP là `roslyn.nvim` (có Razor, tức `.cshtml` và `.razor`; `roslyn_ls` của nvim-lspconfig thì không). Ba công cụ cài bằng `mise install` chứ không qua Mason, vì Mason đang giữ `roslyn-language-server` cũ hơn mức roslyn.nvim yêu cầu và `netcoredbg` chỉ có bản x86_64 (macOS arm64 phải chạy qua Rosetta). Debug: `netcoredbg` qua nvim-dap, cấu hình "C#: build and launch" tự `dotnet build` rồi chạy dll của project.
- `:Scaffold` (`<leader>cs`) làm việc như "Add > New Scaffolded Item" của Visual Studio: đứng trong file model, chọn controller + view (MVC), một view riêng, Razor Pages, Blazor hoặc Minimal API. Model lấy từ class đang đứng, DbContext tự tìm trong project (không thấy thì hỏi tên), file sinh ra mở ngay và nằm trong quickfix (`<leader>ql`). `:Scaffold!` ghi đè file đã có. Engine là `dotnet-aspnet-codegenerator`, nên project cần các package `Microsoft.VisualStudio.Web.CodeGeneration.Design` và `Microsoft.EntityFrameworkCore.SqlServer` / `.Tools` (Blazor thêm `Microsoft.AspNetCore.Components.QuickGrid`, Minimal API thêm `Microsoft.AspNetCore.OpenApi` nếu bật OpenAPI); thiếu gói nào tool tự báo.

## Odoo

`odoo_ls` chỉ gắn vào `python` và `xml` khi project có `odools.toml`. Binary và typeshed do `./install.sh odoo` cài, bản và sha256 ghim trong `scripts/odoo-ls.sh`. Nâng bản: sửa `VERSION` và sha256 theo trang release, đọc ghi chú phát hành và `config_schema.json` của release đó trước (khoá của `odools.toml` có thể đổi). Bản cũ được giữ thành `odoo_ls_server.<bản cũ>` và `typeshed.<bản cũ>`; quay lại bằng `mv` ngược.
