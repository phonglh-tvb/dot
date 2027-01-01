# 0004: Đổi theme iTerm và Neovim bằng một lệnh

- **Trạng thái:** đã làm
- **Ngày:** 2027-01-01
- **PR:** #46
- **Liên quan:** [scripts/theme.sh](../../scripts/theme.sh), [scripts/theme-palettes.tsv](../../scripts/theme-palettes.tsv), [config/nvim/lua/configs/theme.lua](../../config/nvim/lua/configs/theme.lua), [docs/themes.md](../themes.md), [spec 0002](0002-nvim-drop-nvchad.md)

## Bối cảnh

Sau khi bỏ NvChad (spec 0002), giao diện chỉ còn Rose Pine và đi theo sáng / tối của hệ thống: iTerm có hai bảng màu Light và Dark, Neovim theo màu nền terminal, tmux dùng tên màu ANSI nên ăn theo iTerm. Muốn thử theme khác thì phải sửa tay cả hai nơi: nhập file `.itermcolors` vào iTerm (và chỉ đổi được khi iTerm đã thoát, vì iTerm ghi đè cấu hình lúc thoát), rồi đổi plugin và `colorscheme` trong Neovim. Không có cách ép sáng hay tối độc lập với hệ thống.

## Mục tiêu

- Một lệnh `theme <tên> [auto|light|dark]` đổi cả iTerm và Neovim, đang chạy cũng đổi ngay, không cần thoát app.
- Có sẵn năm theme ngoài Rose Pine (Catppuccin, Tokyo Night, Gruvbox, Everforest, Kanagawa), mỗi theme đủ bản sáng và tối.
- Chế độ `auto` theo hệ thống như bây giờ; `light` và `dark` cố định bất kể hệ thống.
- Chưa chọn gì thì giữ đúng hành vi cũ (`rose-pine auto`), không ai thấy khác.
- Không sửa profile `Default` của iTerm.

Ngoài phạm vi: lazygit và Ghostty (đang ghim mã màu Rose Pine), Terminal.app và terminal khác, đổi theme theo giờ trong ngày.

## Thiết kế

**Trạng thái chung.** Một dòng `<theme> <chế độ>` ở `~/.local/state/dot/theme` (`$THEME_STATE` đổi được). Nằm ngoài repo vì là lựa chọn riêng của từng máy. Ghi bằng file tạm rồi `mv` nên người đọc không bao giờ thấy file dở dang. Thiếu file hoặc file hỏng thì là `rose-pine auto`.

**Bảng màu** ở `scripts/theme-palettes.tsv`: mỗi dòng một theme ở một chế độ, gồm nền, chữ, đậm, con trỏ, vùng chọn và 16 màu ANSI. Các giá trị đọc ra nguyên văn từ file `.itermcolors` chính thức của từng theme bằng một script chạy một lần (không gõ tay). Chỉ chỉnh hai chỗ, đều ở Everforest. Một là nền, vì bộ iTerm có sẵn dùng `#232a2e` còn plugin Neovim dùng `#2d353b`, lệch nhau sẽ thấy vệt giữa vùng nvim và phần còn lại của cửa sổ. Hai là bản sáng, thêm sau khi dùng thử ở [PR #48](https://github.com/phonglh-tvb/dot/pull/48): bộ có sẵn dùng y nguyên 8 màu pastel của bản tối và chữ chính chỉ 5,2:1 nên khó đọc; chữ chính thành `#232a2e` (13,5:1), màu thường hạ độ sáng tới 4,5:1 (giữ sắc độ), màu sáng tới 4:1 vì iTerm bật `Use Bright Bold` nên chữ đậm có màu dùng chúng. Neovim dùng cùng giá trị qua `g:everforest_colors_override` đặt trong `ColorSchemePre` (chạy cả khi Neovim tự nạp lại theme lúc `background` đổi), cộng một chỉnh riêng cho số dòng (plugin dùng màu nền `bg5` cho nó, 1,7:1).

**Neovim** (`configs/theme.lua`): năm plugin mới chỉ được cài (`plugins.lua`); theme nào chạy do trạng thái quyết định. Đọc trạng thái lúc khởi động, rồi theo dõi thư mục chứa nó bằng `vim.uv.new_fs_event` (phải theo dõi thư mục vì `mv` làm đổi file chứ không sửa nội dung) và nạp lại sau 50 ms gộp sự kiện. `auto` để Neovim tự đặt `background` theo màu nền terminal như trước; `light` / `dark` đặt thẳng `background`, và từ đó Neovim không dò lại terminal nữa. Từ cố định trở về `auto` lúc đang chạy thì hỏi macOS (`defaults read -g AppleInterfaceStyle`) vì `background` đã bị đặt tay.

**iTerm.** `theme.sh` ghi một [profile động](https://iterm2.com/documentation-dynamic-profiles.html) tên `dot-theme` vào `~/Library/Application Support/iTerm2/DynamicProfiles/`, kế thừa `Default` qua `Dynamic Profile Parent Name` (font, phím, cỡ chữ giữ nguyên, chỉ thay màu). Ở `auto` profile bật "tách màu sáng / tối" với hai bảng của theme; ở `light` / `dark` thì tắt tách màu và cả ba bộ khoá (`Color`, `Color (Light)`, `Color (Dark)`) cùng là một bảng, nên hệ thống đổi sáng / tối cũng không ảnh hưởng. Định dạng là plist XML chứ không phải JSON vì `plutil -lint` kiểm được XML (không đọc được JSON): script kiểm plist trước khi đặt vào thư mục iTerm theo dõi, và chỉ ghi lại khi nội dung đổi. Cửa sổ đang dùng profile này đổi màu ngay khi file đổi.

Phiên còn ở profile `Default` thì không dùng được profile mới. Mã escape `SetProfile` của iTerm không chạy khi thử (xem bên dưới), nên `theme.sh` hỏi iTerm qua AppleScript danh sách phiên cùng tty, rồi với phiên ở `Default` ghi thẳng chuỗi `SetColors` (`OSC 1337`) vào tty của nó. Đổi ngay nhưng chỉ tạm, vì iTerm nạp lại màu của profile khi hệ thống đổi sáng / tối. Muốn bền và cửa sổ mới cũng theo thì đặt `dot-theme` làm profile mặc định, một lần, trong Settings. Không có cách làm việc đó từ dòng lệnh khi iTerm đang chạy.

**Hàm fish** `theme` (`config/fish/functions/theme.fish`) chỉ là vỏ gọi `scripts/theme.sh`. Lệnh `list` ở terminal in dải màu xem trước bằng màu thật 24-bit.

## Phương án đã cân nhắc

- **Sửa màu ngay trong profile `Default`** (cách đã dùng cho Rose Pine Dawn): chỉ làm được khi iTerm đã thoát vì iTerm ghi đè cấu hình lúc thoát, nên không thể là "một lệnh".
- **Python API của iTerm**: đổi được profile đang chạy, nhưng cần bật API trong Settings, cài thư viện `iterm2` và cấp quyền Automation; nặng hơn hẳn một file plist.
- **Chỉ dùng mã escape** (đặt màu phiên khi mở shell): không bền qua lần iTerm nạp lại màu profile, nên không đứng vững ở chế độ `auto`.
- **Mười lăm profile** (mỗi theme ba chế độ): danh sách profile trong iTerm dài và rối; một profile được ghi lại là đủ.
- **Đổi profile phiên bằng `SetProfile`**: đã thử trên iTerm 3.7.11 bằng `OSC 1337` và `OSC 50`, từ ngoài qua tty lẫn từ trong phiên, đều bị bỏ qua dù profile có tồn tại (tạo cửa sổ thẳng bằng profile đó thì được). Không rõ nguyên nhân, nên dùng `SetColors` cho phiên `Default`.
- **Đặt profile động làm mặc định từ dòng lệnh**: `defaults write "Default Bookmark Guid"` không có hiệu lực khi iTerm đang chạy.

## Đánh đổi và đường lui

- Một bước tay duy nhất (đặt `dot-theme` làm mặc định); làm sau cũng được, trong lúc đó cửa sổ `Default` vẫn đổi màu được nhưng chỉ tạm.
- Profile động làm iTerm có thêm một mục "dot-theme" trong danh sách profile.
- File plist hỏng làm iTerm bỏ qua cả thư mục profile động và báo lỗi (đã gặp khi thử bằng JSON sai): vì vậy luôn kiểm bằng `plutil -lint` trước khi đặt file vào.
- Lúc thử từng thấy iTerm nạp profile mới chậm tới hơn chục giây (lúc thư mục còn kẹt trạng thái lỗi từ file hỏng trước đó); khi bình thường là dưới một giây. Phiên `Default` không phụ thuộc vào độ trễ này vì nhận màu trực tiếp.
- Lùi lại: đặt `Default` làm mặc định, xoá `dot-theme.plist` và `~/.local/state/dot/theme`; Neovim về `rose-pine auto`. Gỡ hẳn thì revert PR.

## Kiểm chứng

| Việc | Cách kiểm | Kết quả |
|---|---|---|
| Script | `bash -n`, `shellcheck`, `shfmt -d -i 2 -ci` | sạch |
| Logic, bash 3.2 và awk BSD | 37 phép kiểm trong HOME tạm (`THEME_TTY` trỏ vào tty không tồn tại để không chạm phiên iTerm thật): đổi theme, giữ chế độ, đầu vào sai, file trạng thái hỏng, chạy lại không ghi lại profile, `THEME_NO_ITERM`, `THEME_STATE` | 37/37 |
| Màu | đọc plist sinh ra, so từng màu (nền, chữ, đậm, con trỏ, vùng chọn, 16 ANSI) với file `.itermcolors` gốc, cả ba bộ khoá, 6 theme × 3 chế độ | 18/18 tổ hợp khớp; `rose-pine` khớp profile `Default` hiện tại nên cài xong mà chưa chọn gì thì không khác |
| Linux (bash 5, mawk) | cùng bộ sinh profile trong container Ubuntu 24.04, so mã băm với macOS | 18/18 giống hệt |
| Neovim | `NVIM_APPNAME=nvim-test`: 12 tổ hợp theme × chế độ, so `Normal.bg` của nvim với cột `bg` của bảng màu | 12/12 trùng |
| Neovim tự nạp lại | `mv` file trạng thái qua nhiều giá trị trong một phiên nvim đang chạy, gồm cố định về `auto` và file hỏng | đổi đúng ở mọi bước |
| Neovim sức khoẻ | `:checkhealth vim.deprecated` với từng theme; khởi động | chỉ còn cảnh báo cũ của plenary; khoảng 91 đến 95 ms |
| iTerm thật | hai cửa sổ thử, một ở `Default` một ở `dot-theme`, chạy `theme.sh` sáu lần và đọc `background color` qua AppleScript | cả hai cửa sổ đổi cùng màu, lệnh chạy khoảng 0,5 s, cửa sổ `dot-theme` khớp sau khoảng 0,4 s |
| Hàm fish | gọi qua symlink giống `~/.config/fish` | chạy đúng |

Chưa kiểm: hệ thống đổi sáng / tối thật khi đang ở `dot-theme` (chỉ kiểm được khoá sáng / tối đúng, không đổi cài đặt macOS của người dùng để thử); tự dò nền terminal của Neovim qua tmux ở chế độ `auto`.

## Câu hỏi mở

- lazygit và Ghostty có nên chuyển sang màu ANSI / theme của Ghostty để đổi theo lệnh này không (đổi giao diện hiện có nên chưa làm).
- Có cần một bước `theme` trong `install.sh` để máy mới tự ghi profile iTerm không.
