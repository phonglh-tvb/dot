# Cách dùng Neovim

Hướng dẫn dùng hằng ngày: phím tắt và quy trình làm việc. Cấu hình được dựng thế nào (plugin, LSP, vì sao chọn công cụ nào) xem [docs/neovim.md](../../docs/neovim.md).

Phím leader là `Space`. Bảng dưới đây khớp với `lua/mappings.lua` và `lua/configs/lspconfig.lua`; đổi phím thì sửa cả file này.

## Bắt đầu

- Mở nvim trong thư mục dự án (`cd <dự án> && nvim`): LSP tìm gốc dự án từ file đang mở.
- Quên phím: nhấn `Space` rồi chờ, which-key hiện các phím tiếp theo. `Space wK` liệt kê mọi phím.
- `;` thay cho `:` (vào chế độ lệnh), `jk` thoát insert mode, `Ctrl-s` lưu file.

## Tìm và mở file

| Phím | Việc |
|---|---|
| `Ctrl-n` / `Space e` | Bật/tắt cây thư mục / nhảy vào cây thư mục |
| `Space ff` | Tìm file theo tên (`Space fa` tìm cả file ẩn và file bị ignore) |
| `Space fw` | Tìm chữ trong toàn dự án (live grep) |
| `Space fo` / `Space fb` | File mở gần đây / các buffer đang mở |
| `Tab` / `Shift-Tab` / `Space x` | Sang buffer sau / buffer trước / đóng buffer (cửa sổ giữ nguyên; buffer có thay đổi chưa lưu thì giữ lại và báo) |
| `Ctrl-h/j/k/l` | Chuyển qua lại giữa các cửa sổ chia |

## Viết code (LSP)

| Phím | Việc |
|---|---|
| Gõ chữ | Gợi ý tự hiện. `Tab`/`Shift-Tab` chọn, `Ctrl-y` chấp nhận, `Ctrl-Space` gọi gợi ý bằng tay |
| `K` | Xem tài liệu, kiểu dữ liệu của thứ dưới con trỏ |
| `gd` / `gD` / `Space D` | Tới định nghĩa / khai báo / định nghĩa kiểu |
| `grr` / `gri` | Tìm mọi chỗ dùng / tìm implementation |
| `Space ra` (hoặc `grn`) | Đổi tên ở mọi nơi |
| `gra` | Code action: thêm `using`/import, sửa lỗi nhanh, tách biến... |
| `Space fm` | Format file (conform; ngôn ngữ không có formatter riêng thì dùng LSP) |
| `Space uh` | Bật/tắt inlay hint (kiểu ngầm định, tên tham số) |
| `]d` / `[d` | Nhảy tới lỗi sau / lỗi trước |
| `Space fd` / `Space qd` | Danh sách lỗi trong Telescope / trong quickfix |
| `Space fs` / `Space fS` | Symbol trong file / trong toàn dự án |
| `Space /` | Comment hoặc bỏ comment dòng (visual mode: cả vùng chọn) |

LSP bị đơ thì `:lsp restart`; kiểm tra bằng `:checkhealth vim.lsp`.

## Đọc code

| Phím | Việc |
|---|---|
| `Space ft` | Tìm mọi nhãn `TODO`, `FIXME`, `HACK`, `WARN`, `PERF`, `NOTE`, `TEST` trong dự án (Telescope) |
| `]n` / `[n` | Nhảy tới nhãn sau / nhãn trước trong file đang mở |
| `Space gl` / `Space gL` | Chép / mở link GitHub của dòng đang đứng (visual mode: của cả vùng chọn) |
| `:GitLink blame` | Như trên nhưng ra trang blame; `:GitLink default_branch` ghim vào nhánh chính |
| `:HighlightColors Toggle` | Bật/tắt ô màu hiện cạnh `#eb6f92`, `rgb(...)`, `hsl(...)`, tên màu và class Tailwind |

Nhãn không có dấu ở cột trái (cột đó để dành cho dấu của git và của lỗi), chỉ được tô màu trong comment.
`]t` / `[t` vẫn là `:tnext` / `:tprevious` của Neovim, không bị đổi.

## Git

Cột trái có dấu cho dòng thêm, sửa, xoá so với git (gitsigns); phần đã stage hiện màu nhạt hơn.

| Phím | Việc |
|---|---|
| `]c` / `[c` | Nhảy tới đoạn thay đổi (hunk) sau / trước. Trong diff mode (`:diffsplit`, `git difftool`) vẫn là nhảy giữa các chỗ khác nhau của diff như gốc |
| `Space gp` | Xem hunk dưới con trỏ (bản cũ và bản mới) trong cửa sổ nổi |
| `Space gh` | Stage hunk dưới con trỏ; gọi lại trên hunk đã stage thì bỏ stage. Visual mode: chỉ stage các dòng đang chọn |
| `Space gb` | Dòng này do commit nào, ai, khi nào, kèm message đầy đủ (cửa sổ nổi) |
| `Space gB` | Blame cả file thành một cột bên trái, cuộn cùng file |
| `Space gt` | Các file đang thay đổi (Telescope) |

Commit, đẩy, xem lịch sử thì dùng lazygit: `prefix G` trong tmux ([docs/git.md](../../docs/git.md)).

## Chép để dán chỗ khác

Mọi lệnh chép đi thẳng vào clipboard hệ thống; vùng vừa yank nháy sáng một chút để thấy đã chép gì.

| Phím | Việc |
|---|---|
| `Space yf` | Chép đường dẫn (tính từ thư mục đang mở nvim) kèm dòng: `src/app.ts#L42`; visual mode ra cả khoảng `#L10-20`. Dán vào PR, Jira, Claude Code |
| `Space yp` | Như trên nhưng đường dẫn tuyệt đối |
| `Space cc` | (visual mode) Chép vùng chọn thành khối code Markdown kèm tên file và dòng đầu: ```` ```ts filename="src/app.ts" line=42 ```` |
| `Space gl` | Chép link GitHub của dòng (xem Đọc code) |
| `Ctrl-c` | Chép cả file |

## Giao diện và terminal

| Phím | Việc |
|---|---|
| `Space h` / `Space v` | Mở terminal mới chia ngang / chia dọc |
| `Alt-h` / `Alt-v` / `Alt-i` | Bật/tắt terminal nằm ngang / nằm dọc / nổi giữa màn hình; tắt là ẩn, shell và lịch sử còn nguyên cho lần bật sau |
| `Ctrl-x` | Thoát terminal mode để di chuyển như buffer thường |
| `Space th` | Chọn colorscheme (Telescope, có xem trước) |

Theme và nền sáng / tối do lệnh `theme` quyết định (xem [docs/themes.md](../../docs/themes.md)); chưa chọn gì thì Rose Pine theo terminal (iTerm sáng thì nvim dùng Dawn). Đổi tay tạm: `:set background=light` hoặc `dark`.

## Debug

Dùng chung cho mọi ngôn ngữ có cấu hình nvim-dap (Go, Python, JS/TS, C/C++, C#; Rust và Java do rustaceanvim và nvim-jdtls tự cấu hình).

| Phím | Việc |
|---|---|
| `Space db` / `Space dB` | Đặt breakpoint / breakpoint có điều kiện |
| `Space dc` | Bắt đầu debug (lần đầu chọn cấu hình) hoặc chạy tiếp |
| `Space do` / `Space di` / `Space dO` | Step over / step into / step out |
| `Space de` | Xem giá trị biểu thức dưới con trỏ hoặc vùng chọn |
| `Space du` / `Space dr` | Bật/tắt giao diện debug / REPL |
| `Space dl` / `Space dt` | Chạy lại lần debug trước / dừng debug |

## C / C++

clangd lo completion, báo lỗi và nhảy tới định nghĩa, nhưng cần cờ biên dịch của từng file mới tìm được header của dự án; thiếu thì `#include "util.hpp"` báo `file not found`.

- **Dự án CMake.** `cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug -DCMAKE_EXPORT_COMPILE_COMMANDS=ON` rồi `cmake --build build`. clangd tự tìm `build/compile_commands.json`, không cần symlink. Repo không cài CMake để máy nhẹ: cần thì `brew install cmake`.
- **Dự án khác.** Ghi cờ biên dịch vào `compile_flags.txt` ở gốc dự án, mỗi dòng một cờ, ví dụ `-std=c++20` và `-Iinclude`.

`Space fm` format C và C++ bằng clang-format, theo file `.clang-format` của dự án. Tạo file đó từ một kiểu có sẵn bằng `:!clang-format -style=llvm -dump-config > .clang-format` (gõ trong nvim, vì clang-format của Mason chỉ có trong `PATH` của nvim).

**Debug.** Build kèm thông tin debug (`-g`, hoặc `CMAKE_BUILD_TYPE=Debug` như trên). `Space dc` rồi chọn "C/C++: launch" để chọn file chạy được dưới thư mục làm việc, "C/C++: launch with arguments" để nhập thêm tham số, hoặc "C/C++: attach to process". Cấu hình debug không tự build trước.

## C# / .NET

Cần `mise install` để có `dotnet`, `roslyn-language-server`, `netcoredbg` và `dotnet-aspnet-codegenerator`.

**LSP.** Mở file `.cs`, `.cshtml` hoặc `.razor` trong thư mục có `.csproj` hoặc `.sln` là Roslyn tự chạy; lần đầu mất vài giây để nạp dự án. Thư mục có nhiều solution thì chọn bằng `:Roslyn target`. Kiểm tra bằng `:checkhealth roslyn`.

**Sinh code: `:Scaffold` (`Space cs`).**

1. Mở file model, ví dụ `Models/Product.cs`.
2. `Space cs`, chọn kiểu sinh: controller kèm view (MVC), một view riêng, Razor Pages, Blazor hoặc Minimal API.
3. Trả lời vài câu hỏi; giá trị mặc định thường dùng được luôn. DbContext có sẵn trong dự án thì tự dùng.
4. File sinh ra mở ngay, danh sách đầy đủ ở quickfix (`Space ql`). `:Scaffold!` ghi đè file đã có.

Dự án cần các package scaffold liệt kê trong [docs/neovim.md](../../docs/neovim.md). Khi tool tạo DbContext mới, nó ghi connection string LocalDB (chỉ có trên Windows): trên macOS và Linux đổi sang database thật, ví dụ Postgres của `docker/docker-compose.yml`.

**Debug.** `Space dc` rồi chọn "C#: build and launch" (tự `dotnet build` rồi chạy dll của dự án) hoặc "C#: attach to process". Cấu hình này chạy thẳng dll nên không đọc `Properties/launchSettings.json`: app web nghe ở `http://localhost:5000` thay vì cổng của `dotnet run`.

**Quy trình thường gặp** (dự án ASP.NET dùng EF Core):

1. Sửa hoặc thêm model.
2. `Space cs` để sinh controller và view.
3. `Alt-i` mở terminal: `dotnet ef migrations add <Tên>` rồi `dotnet ef database update`. `dotnet-ef` cài làm local tool của dự án: `dotnet new tool-manifest && dotnet tool install dotnet-ef`.
4. `dotnet run` để chạy, hoặc `Space dc` để debug.

## Bảo trì

- Cập nhật plugin: `:lua vim.pack.update()`, xem thay đổi, `:write` để chấp nhận, rồi commit `nvim-pack-lock.json` qua PR.
- LSP, formatter, debug adapter của các ngôn ngữ khác do Mason quản lý (`:Mason`, danh sách ở `lua/configs/tools.lua`). Công cụ C# do mise quản lý: `mise upgrade --no-prune`.
- Trình biên dịch C/C++ không qua Mason: macOS dùng Xcode Command Line Tools (`xcode-select --install`), Linux dùng `build-essential` trong `Aptfile`.
- Sau khi nâng cấp Neovim hay plugin: `:checkhealth vim.deprecated` phải sạch.
