# Theme sáng / tối cho iTerm và Neovim

Một lệnh đổi cả iTerm lẫn Neovim sang cùng một theme, cùng sáng hoặc cùng tối. Thiết kế và lý do ở [spec 0004](specs/0004-themes.md).

```sh
theme catppuccin dark     # fish; ở shell khác gõ scripts/theme.sh catppuccin dark
theme gruvbox             # đổi theme, giữ chế độ đang dùng
theme light               # giữ theme, đổi sang sáng
theme auto                # theo hệ thống
theme list                # các theme có sẵn, kèm màu xem trước
theme                     # đang dùng gì
```

## Lệnh

| Lệnh | Làm gì |
|---|---|
| `theme <tên> [auto\|light\|dark]` | đổi theme; bỏ chế độ thì giữ chế độ hiện tại |
| `theme auto\|light\|dark` | giữ theme, đổi chế độ |
| `theme list` | liệt kê theme (ở terminal thì kèm dải màu xem trước; bị pipe thì chỉ in tên, mỗi tên một dòng) |
| `theme apply` | áp lại trạng thái hiện tại lên iTerm: sau khi cập nhật repo, hoặc khi thấy cửa sổ iTerm chưa đổi |
| `theme` | in theme, chế độ, và iTerm đã sẵn sàng chưa |

## Theme có sẵn

| Tên | Tối | Sáng | Plugin Neovim |
|---|---|---|---|
| `rose-pine` (mặc định) | Main | Dawn | `rose-pine/neovim` |
| `catppuccin` | Mocha | Latte | `catppuccin/nvim` |
| `tokyonight` | Night | Day | `folke/tokyonight.nvim` |
| `gruvbox` | Dark | Light | `ellisonleao/gruvbox.nvim` |
| `everforest` | Dark (medium) | Light (medium, đã chỉnh độ tương phản) | `sainnhe/everforest` |
| `kanagawa` | Wave | Lotus | `rebelot/kanagawa.nvim` |

**Everforest sáng đã chỉnh riêng** vì bản gốc khó đọc: chữ chính `#5c6a72` chỉ 5,2:1 trên nền kem, comment 2,6:1, các màu chỉ 2 đến 3:1, và bộ iTerm có sẵn dùng lại y nguyên 8 màu pastel của bản tối (`yellow` 2,1:1). Bản chỉnh: chữ `#232a2e` (13,5:1); màu cú pháp và ANSI thường giữ sắc độ nhưng hạ độ sáng tới 4,5:1; màu sáng (chữ đậm có màu) 4:1. Bản tối giữ nguyên. Giá trị nằm ở hàng `everforest light` của [scripts/theme-palettes.tsv](../scripts/theme-palettes.tsv) (iTerm) và `everforest_light` trong [config/nvim/lua/configs/theme.lua](../config/nvim/lua/configs/theme.lua) (Neovim); hai nơi phải giống nhau.

Chưa chọn gì thì là `rose-pine auto`, đúng như trước khi có lệnh này. tmux chỉ dùng tên màu ANSI nên tự theo bảng màu của iTerm, không cần làm gì thêm.

## Chế độ

- **auto**: theo hệ thống. iTerm tự chuyển sáng / tối theo macOS (mỗi theme có cả hai bảng màu), Neovim theo màu nền terminal.
- **light** / **dark**: cố định, không đổi khi hệ thống đổi. Hợp để ép nền sáng giữa ban ngày trong khi macOS đang tối, hoặc ngược lại.

## Cài một lần trên máy

Sau khi cập nhật repo:

1. `git pull` ở checkout chính, rồi mở `nvim`: vim.pack hỏi cài năm plugin theme mới, trả lời yes.
2. `scripts/theme.sh apply`: tạo profile iTerm `dot-theme`. Các cửa sổ đang mở ở profile `Default` đổi màu ngay bằng mã escape, nhưng chỉ tạm (xem Giới hạn).
3. Một lần, trong iTerm: Settings > Profiles > `dot-theme` > Other Actions > **Set as Default**. Để cửa sổ và tab mở sau này cũng dùng profile này. Không làm bước này thì cửa sổ mới vẫn dùng `Default` (Rose Pine) cho tới khi chạy lại `theme`.

Profile `dot-theme` kế thừa profile `Default` nên font, phím, cỡ chữ giữ nguyên; nó chỉ thay bảng màu. Profile `Default` của bạn không bị sửa, muốn về như cũ thì đặt lại `Default` làm mặc định.

## Cách hoạt động

- Trạng thái là một dòng `<theme> <chế độ>` ở `~/.local/state/dot/theme` (ngoài repo, riêng từng máy).
- **Neovim** đọc file này lúc khởi động và theo dõi thư mục chứa nó, nên bản đang mở tự đổi trong chưa tới một giây ([lua/configs/theme.lua](../config/nvim/lua/configs/theme.lua)).
- **iTerm**: `scripts/theme.sh` ghi profile động `dot-theme` vào `~/Library/Application Support/iTerm2/DynamicProfiles/`. iTerm theo dõi thư mục này và nạp lại tức thì, cửa sổ đang dùng profile đó đổi màu ngay. Bảng màu lấy từ [scripts/theme-palettes.tsv](../scripts/theme-palettes.tsv). Cửa sổ còn ở `Default` không dùng được profile này (mã `SetProfile` của iTerm 3.7.11 không có tác dụng khi thử), nên được đẩy thẳng bảng màu bằng mã escape `SetColors`: đổi ngay, nhưng chỉ tạm.
- Profile ở chế độ auto bật "tách màu sáng / tối" của iTerm với hai bảng của theme; ở chế độ cố định thì tắt tách màu và dùng đúng một bảng.

## Thêm theme

1. Thêm hai dòng `dark` và `light` vào [scripts/theme-palettes.tsv](../scripts/theme-palettes.tsv) (lấy từ file `.itermcolors` chính thức của theme).
2. Thêm plugin vào `config/nvim/lua/plugins.lua` và một mục cùng tên trong `themes` ở `lua/configs/theme.lua`.
3. Chọn `bg` của bảng trùng màu nền của plugin Neovim, nếu không sẽ có vệt lệch giữa vùng nvim và phần terminal còn lại. Kiểm bằng `nvim --headless -c 'lua print(string.format("#%06x", vim.api.nvim_get_hl(0, {name="Normal"}).bg))' -c qa`.

## Giới hạn

- **lazygit** và **Ghostty** đang ghim cứng màu Rose Pine nên không đổi theo lệnh này. Các công cụ dùng tên màu ANSI (tmux, `git diff`, `ls`) thì đổi theo iTerm.
- Chỉ iTerm trên macOS được đổi màu. Ở terminal khác hay trên Linux, lệnh vẫn đổi Neovim; màu terminal tự chọn và Neovim ở chế độ auto theo nền terminal đó.
- Phiên iTerm dùng profile khác `Default` và `dot-theme` (ví dụ profile SSH riêng) không bị đụng tới.
- Màu đẩy tạm vào cửa sổ `Default` mất khi hệ thống đổi sáng / tối (iTerm nạp lại màu của profile). Cửa sổ nào cũng nên dùng `dot-theme`: đặt làm mặc định rồi mở cửa sổ mới.

## Khi có sự cố

| Hiện tượng | Xử lý |
|---|---|
| Neovim đổi mà iTerm chưa đổi | `theme apply`; nếu vẫn không thì `theme` để xem profile đã có chưa |
| iTerm hiện cảnh báo về Dynamic Profiles | file profile hỏng: xoá `~/Library/Application Support/iTerm2/DynamicProfiles/dot-theme.plist` rồi `theme apply` (script kiểm plist bằng `plutil -lint` trước khi ghi nên ít khi gặp) |
| Cửa sổ mới mở vẫn Rose Pine | chưa đặt `dot-theme` làm profile mặc định, xem bước 3 ở trên |
| Muốn bỏ hẳn | đặt lại `Default` làm mặc định, xoá file profile ở trên và `~/.local/state/dot/theme`; Neovim về `rose-pine auto` |
