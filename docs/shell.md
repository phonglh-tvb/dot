# Shell, tmux và SSH

## Shell

Shell tương tác chính là fish (`config/fish`). Zsh vẫn có cấu hình tối thiểu vì công cụ và IDE hay chạy zsh: `.zprofile` nạp Homebrew và `mise` (shims, nên `node`, `go`... đúng bản ở mọi nơi), `.zshrc` chỉ có prompt starship, atuin, zoxide, direnv, fzf và vài alias. Không dùng oh-my-zsh.

Những chỗ gắn với macOS trong fish, tmux và git đã có nhánh cho Linux, xem [linux.md](linux.md).

Khi mở phiên fish tương tác, Fastfetch tự chạy nếu đã cài. [Cấu hình Fastfetch](../config/fastfetch/config.jsonc) dùng logo nhỏ của hệ điều hành. Tám dòng hiển thị OS, host, kernel, CPU, RAM, ổ đĩa gốc, shell và terminal. Nhãn dùng chữ và được đệm tới tám ký tự để vạch phân cách và giá trị thẳng cột. Bố cục dựa trên [mẫu rxfetch tối giản trên Reddit](https://www.reddit.com/r/fastfetch/comments/1ptq2w0/minimal_fastfetch_config_inspired_by_rxfetch/).

### Hàm fish

`config/fish/functions/*.fish` tự nạp khi gọi lần đầu (một file một hàm, trùng tên hàm).

| Hàm | Làm gì |
|---|---|
| `cpwd` | chép đường dẫn thư mục hiện tại vào clipboard, `$HOME` rút thành `~`; chọn `pbcopy` / `wl-copy` / `xclip` theo máy |
| `wt` | liệt kê worktree của repo hiện tại (`nhánh → đường dẫn`), chọn bằng fzf rồi `cd` vào — repo này làm việc theo worktree, xem [AGENTS.md](../AGENTS.md) |
| `pkg-scan` | quét một gói npm trước khi cài (socket.dev, Trivy, OSV, `npm audit`) |
| `pkg-scan-docker` | như trên nhưng chạy trong container `pkg-scanner` |
| `safe-npm` / `safe-pnpm` | bọc `npm` / `pnpm`: quét trước khi `install` / `add`. Chỉ chạy khi `PKG_SECURITY_ENABLED` là `1`, mặc định `0` nên không đổi gì |

### Runtime do mise quản lý

Hai shell bật mise theo hai cách khác nhau, nên hành vi cũng khác:

- **zsh**: `config/.zshenv` → `.zprofile` chạy `mise activate zsh --shims`. PATH chỉ có `~/.local/share/mise/shims`; mỗi lệnh gọi mise để tìm đúng bản.
- **fish**: repo không cấu hình gì — Homebrew tự đặt `/opt/homebrew/share/fish/vendor_conf.d/mise-activate.fish`, chạy `mise activate fish`. PATH được sửa lại mỗi lần đổi thư mục (`MISE_FISH_AUTO_ACTIVATE=0` để tắt).

Phiên bản khai báo ở [config/mise/config.toml](../config/mise/config.toml). Ngoài file đó, mise còn đọc
`.nvmrc` và `.node-version` của từng project vì `idiomatic_version_file_enable_tools = ["node"]`:

```sh
mise current node     # bản đang dùng ở thư mục này
mise ls node          # các bản đã cài
```

> Project nào ghi một bản node **chưa cài** thì lần đầu `cd` vào đó mise sẽ tự tải bản ấy rồi mới chạy
> (node 22 mất khoảng 7 giây, gần 190 MB). Không muốn vậy thì bỏ khoá đó khỏi `config/mise/config.toml`.

## tmux

Prefix là `C-f`; `C-f C-f` gửi `C-f` thật xuống ứng dụng. Cấu hình ở
[config/tmux/tmux.conf](../config/tmux/tmux.conf). Giao diện gọn, không có mã màu hex nào mà chỉ dùng tên màu ANSI và màu mặc định của terminal, nên tự theo bảng màu sáng / tối của terminal (và theo lệnh `theme`, xem [themes.md](themes.md)). Thanh trạng thái có `[tên phiên]` (đổi màu khi đang gõ prefix hoặc ở copy mode), danh sách cửa sổ (hiện tại tím đậm, có hoạt động thì xanh lá, có chuông thì đỏ), ngày giờ.

| Phím | Làm gì |
|---|---|
| `prefix r` | nạp lại `tmux.conf` |
| `prefix Enter` | vào copy mode (vi: `v` chọn, `y` chép) |
| `prefix \` / `prefix -` | chia dọc / ngang, pane mới giữ thư mục hiện tại |
| `prefix t` | cửa sổ mới, giữ thư mục hiện tại |
| `prefix w` | đóng pane |
| `prefix e` | đóng mọi pane khác trong cửa sổ (hỏi lại trước) |
| `prefix h` / `prefix l` | cửa sổ trước / sau, giữ phím được |
| `prefix G` | lazygit trong popup 90% màn hình, mở ở thư mục của pane ([git.md](git.md)) |
| `prefix O` | mở thư mục của pane bằng Finder (macOS) hoặc `xdg-open` (Linux) |
| `prefix C-g` | navi: chọn một lệnh rồi dán vào pane vừa rời |
| `C-h` `C-j` `C-k` `C-l` | nhảy pane không cần prefix; đang ở trong nvim thì phím được gửi cho nvim |
| `M-h` `M-j` `M-k` `M-l` | đổi kích thước pane: dời biên 3 ô sang trái / xuống / lên / phải, cả trong copy mode. Đang ở trong nvim thì phím được gửi cho nvim (`Alt-h` là terminal ngang của nvim); muốn đổi cỡ pane nvim thì bấm từ pane bên cạnh hoặc kéo biên bằng chuột |
| `M-,` / `M-.` | đổi chỗ pane với pane kế |

Phím của plugin: `prefix I` / `U` / `M-u` (tpm cài / cập nhật / dọn plugin), `prefix C-s` / `C-r`
(tmux-resurrect lưu / khôi phục session), `prefix j` (tmux-jump), `prefix y` / `Y` (tmux-yank),
`prefix g` (mở bảng phím `move` của tmux-tilish).

`tmux-tilish` mang bố cục kiểu i3 và chiếm gần hết phím `Alt`: `M-1`…`M-0` chuyển cửa sổ,
`M-H/J/K/L` đổi chỗ pane, `M-s` / `M-v` / `M-t` đổi layout, `M-z` phóng to, `M-Enter` pane mới, `M-Q`
đóng pane, `M-n` đổi tên cửa sổ, `M-E` detach. Phím Alt của tmux đến trước nvim, nên trong tmux
`Alt-v` của nvim (terminal dọc) thành đổi layout.

> Plugin được nạp bằng dòng `run '~/.config/tmux/plugins/tpm/tpm'` và gán phím **sau** những gì đứng
> trước dòng đó, nên trùng phím thì plugin thắng. tilish gán `M-h/j/k/l` thành chọn pane; bốn phím đổi
> kích thước vì thế đặt **dưới** dòng `run` để thắng lại (chọn pane đã có `C-h/j/k/l`). Muốn giữ phím
> nào khác với plugin thì cũng đặt dưới dòng đó. Kiểm bằng `tmux list-keys -T root | grep 'M-h'`.

Lệnh chép vào clipboard chọn theo máy (`pbcopy`, `wl-copy`, `xclip`), xem [linux.md](linux.md).

`TERM` trong pane là `tmux-256color`, để nvim trong tmux in được comment nghiêng và gạch chân cong dưới
lỗi LSP (`screen-256color` không có hai thứ đó). Gạch chân cong còn cần terminfo của terminal ngoài khai báo
`Smulx`: `xterm-ghostty` của Ghostty có. Terminal báo `TERM=xterm-256color` (VS Code, Zed, Terminal.app)
thì không, và tmux bỏ hẳn kiểu gạch đó thay vì lùi về gạch thẳng, nên chữ dưới lỗi không có gạch; muốn
có thì thêm `set -as terminal-overrides ',*:Smulx=\E[4::%p1%dm'` vào `tmux.conf` (ngoặc **đơn**: trong
ngoặc kép tmux nuốt `\E` và terminal in ra chữ `E[4:3m`).

Đổi `TERM` chỉ áp cho pane mở sau khi nạp lại cấu hình, pane cũ giữ giá trị cũ. `ssh` từ trong tmux sang
máy không có terminfo này (máy rất cũ, container tối giản) thì `clear`, `less` báo `unknown terminal type`;
khi đó dùng `TERM=xterm-256color ssh <host>`.

## SSH

Repo chỉ giữ phần mặc định dùng chung ([config/ssh/defaults.conf](../config/ssh/defaults.conf): `AddKeysToAgent`, `UseKeychain` có `IgnoreUnknown` nên chạy được cả trên Linux, `ServerAliveInterval`); host, IP, user và khoá của từng máy ở `~/.ssh` và không bao giờ commit. `link.sh` không đụng `~/.ssh`. Muốn dùng thì tự thêm hai dòng vào **cuối** `~/.ssh/config` (xem chú thích trong file; `Match all` cần thiết để Include không bị gắn vào khối `Host` phía trên, và đặt ở cuối để host cụ thể thắng mặc định).

Khoá có passphrase thì lưu vào Keychain một lần: `/usr/bin/ssh-add --apple-use-keychain ~/.ssh/<khoá>` (dùng bản của macOS, bản Homebrew không có cờ này). Agent trống sau mỗi lần khởi động máy và `git commit` ký bằng khoá đó sẽ hỏi lại passphrase, nên [config/fish/conf.d/ssh-agent.fish](../config/fish/conf.d/ssh-agent.fish) nạp các khoá đã lưu khi mở shell fish đầu tiên sau khi agent khởi động (macOS, ~0,5 giây, một lần).

Ký commit bằng khoá trong 1Password thay vì khoá trên đĩa: xem mục khoá SSH trong [secrets.md](secrets.md).
