# Changelog

Những thay đổi đáng kể của repo, mới nhất ở trên. Repo không đánh số phiên bản nên nhóm theo ngày merge; trong mỗi ngày chia **Thêm / Đổi / Sửa / Bỏ** theo tinh thần [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). `#số` là PR; mã 7 ký tự là commit từ trước khi repo dùng PR. Thiết kế của các việc lớn ở [docs/specs/](docs/specs/README.md).

Cách ghi một dòng mới: mục Commit và PR trong [AGENTS.md](AGENTS.md).

## 2027-01-01

### Thêm

- lazygit có thêm `difftastic` làm renderer diff thứ hai: bấm `|` để chuyển giữa `delta` (mặc định, vẫn như cũ) và `difftastic`, so sánh theo cú pháp nên bỏ được nhiễu do đổi thụt lề, xuống dòng, di chuyển code, hợp khi review refactor. Gói `difftastic` thêm vào `Brewfile`; stage từng dòng không đổi. Cách dùng ở [docs/git.md](docs/git.md). [#49]
- Lệnh `theme` (`scripts/theme.sh`) đổi iTerm và Neovim cùng lúc sang một trong sáu theme (Rose Pine, Catppuccin, Tokyo Night, Gruvbox, Everforest, Kanagawa), cùng sáng, cùng tối hoặc theo hệ thống. Neovim đang mở tự đổi theo, iTerm qua profile động `dot-theme` kế thừa `Default` nên font và phím giữ nguyên. Chưa chọn gì thì vẫn là Rose Pine theo hệ thống. Cách dùng ở [docs/themes.md](docs/themes.md), thiết kế ở [spec 0004](docs/specs/0004-themes.md). [#46]
- `scripts/bookmarks.sh` quản lý bookmark kỹ thuật bằng một file Markdown ngoài repo (mặc định `~/.config/bookmarks/bookmarks.md`): `add` vào đúng thư mục, `list` (lọc theo thư mục / từ khoá), `export` HTML để backup hoặc nhập vào trình duyệt, `sync` gộp từ file `.md` / `.html` / URL, `dedupe` bỏ URL trùng. Cách dùng ở [docs/bookmarks.md](docs/bookmarks.md), thiết kế ở [spec 0003](docs/specs/0003-bookmarks.md). [#45]

### Đổi

- `dotnet` trong mise ghim ở `10` thay vì `latest`, để `mise upgrade` không tự nhảy sang major mới và làm hỏng công cụ C# đi kèm. [#47]
- `config/.gitconfig` dùng tài khoản GitHub của công ty và bỏ khối `includeIf` danh tính riêng cho `~/workspace/personal/`; các chỗ nhắc `~/.gitconfig-personal` trong tài liệu và lời nhắc cuối `install.sh` bỏ theo. [#47]
- Thanh trạng thái tmux dễ nhìn hơn sau lần đưa về mặc định: `[tên phiên]` và cửa sổ hiện tại tím đậm, cửa sổ khác mờ, ngày giờ phân tầng, viền pane đang chọn màu tím; bỏ các cờ `*` `-` `#` và khối trắng đảo màu. Vẫn không có mã hex hay Nerd Font, chỉ dùng tên màu ANSI nên theo được bảng màu sáng / tối của terminal. [#44]

### Sửa

- Everforest bản sáng dễ đọc hơn ở cả iTerm lẫn Neovim: chữ gần đen (`#232a2e`), màu cú pháp và màu ANSI hạ độ sáng để đạt tương phản 4 đến 4,5:1 (trước đó 2 đến 3:1; bộ iTerm có sẵn còn dùng nhầm bảng pastel của bản tối, chữ đậm thì vàng nhạt). Bản tối và các theme khác không đổi. [#48]
- Công thức LaTeX (`$...$`, `$$...$$`) trong file Markdown hiện ngay trong buffer Neovim thay vì nguyên mã nguồn: thêm `utftex` vào `Brewfile` (đổi LaTeX sang ký tự Unicode cho `render-markdown.nvim`) và parser treesitter `latex` vào `configs/treesitter.lua`. Trước đó máy chỉ có parser (cài tay) mà thiếu công cụ chuyển đổi, nên plugin bỏ qua công thức mà không báo lỗi gì; cách kiểm ở [docs/neovim.md](docs/neovim.md). [#50]
- Công thức LaTeX có lệnh mà `utftex` không biết (`\land`, `\lor`, `\gcd`, `\xrightarrow`, `\texttt`, `\bmod`...) không còn bị `render-markdown.nvim` bỏ qua với lỗi `ConvertersFailed`: `scripts/utftex-md.sh` đổi chúng sang lệnh tương đương khi `utftex` báo lỗi, còn công thức `utftex` đã hiểu thì giữ nguyên. Trên 12.869 công thức của repo ghi chú, 283 công thức lỗi nay đều vẽ được. [#51]

## 2026-12-31

### Đổi

- Neovim không còn dùng NvChad: theme là `rose-pine/neovim` ở chế độ tự động nên nvim sáng / tối theo terminal; statusline và terminal tự viết bằng API gốc (`lua/configs/{theme,statusline,term}.lua`); `Tab` / `Shift-Tab` chuyển buffer, `Space x` đóng buffer mà giữ cửa sổ, `Space th` chọn colorscheme bằng Telescope. Phím còn lại giữ nguyên. Thiết kế ở [spec 0002](docs/specs/0002-nvim-drop-nvchad.md); các bước dọn máy ở mô tả PR. [#43]
- tmux về giao diện gần mặc định: bỏ bảng màu Rose Pine cố định, các "viên" bo tròn cần Nerd Font và nhánh git trên thanh trạng thái. Chữ và nền lấy từ terminal nên tự theo chế độ sáng / tối của hệ thống; phím tắt và plugin giữ nguyên. [#42]
- 18 plugin Neovim lên bản mới nhất (nvim-treesitter, nvim-lspconfig, gitsigns, nvim-tree, telescope, conform, rustaceanvim...); chỉ đổi `nvim-pack-lock.json`, cấu hình Lua không đổi. Máy nhận bằng `git pull` rồi `:packupdate ++lockfile` trong nvim; các bước và rủi ro ở mô tả PR. [#41]
- OdooLS lên 1.6.2 (từ 1.6.1): thêm cờ `--color`, cảnh báo khi tsserver cũ hơn 6, sửa lỗi server còn sống sau khi client đóng. Không có khoá `odools.toml` nào đổi. Máy nhận bản mới bằng `git pull` rồi `./install.sh odoo`. [#40]

### Bỏ

- Năm plugin của hệ NvChad (`nvchad/base46`, `nvchad/ui`, `nvzone/volt`, `nvzone/menu`, `nvzone/minty`), `lua/chadrc.lua`, thanh buffer ở trên cùng, phím `Space ch` (bảng tra NvChad) và `Space pt` (chọn terminal ẩn). [#43]

## 2026-12-10

### Thêm

- Mở phiên fish tương tác sẽ tự hiện Fastfetch với logo nhỏ và tám dòng thông tin hệ thống. [#38]

### Sửa

- Vạch phân cách và giá trị Fastfetch thẳng cột ở cả tám dòng. Giao diện dùng nhãn chữ và màu Rosé Pine dịu hơn. [#39]

## 2026-12-06

### Thêm

- Debug C và C++ trong Neovim qua codelldb: build kèm `-g`, `Space dc` rồi chọn file chạy được (có thể nhập thêm tham số) hoặc process để attach. `Space fm` format C++ bằng clang-format như C, file C++ có parser Tree-sitter. Cách để clangd tìm cờ biên dịch của dự án ở [config/nvim/README.md](config/nvim/README.md#c--c). [#36]

### Đổi

- Linux không còn cài `usql`. Tap của nó không có bottle nên Linuxbrew phải build từ source, chậm và tốn đĩa. macOS không đổi. [#37]

## 2026-11-21

### Bỏ

- Hỗ trợ LaTeX và Typst: plugin vimtex và typst-preview, LSP texlab và tinymist, parser treesitter, phím `<leader>m*` trong file tex/typst, MacTeX và `typst` trong Brewfile. Markdown giữ nguyên. Máy đã cài thì sau khi pull chạy `:lua vim.pack.del { "vimtex", "typst-preview.nvim" }`, nếu không vim.pack ghi lại hai plugin vào lockfile. [#35]

## 2026-11-16

### Thêm

- `git mergetool` (và mục "Open external merge tool" của lazygit, phím `M`) mở nvim thay vì `opendiff`: LOCAL | BASE | REMOTE ở trên, file đang sửa ở dưới; không hỏi trước mỗi file, không để lại file `.orig`. Cách dùng và các chỗ dễ vấp ở [docs/git.md](docs/git.md). [#34]

### Sửa

- `Alt-h` / `Alt-j` / `Alt-k` / `Alt-l` trong tmux đổi kích thước pane như `tmux.conf` vốn định, thay vì chọn pane (tmux-tilish gán đè; chọn pane vẫn là `Ctrl-h/j/k/l`). Trong nvim phím được gửi cho nvim, nên `Alt-h` bật terminal ngang của NvChad lại dùng được trong tmux. [#33]

## 2026-11-15

### Thêm

- Phím git trong Neovim: `]c` / `[c` nhảy giữa các đoạn thay đổi, `Space gp` xem, `Space gh` stage hoặc bỏ stage (visual mode: chỉ các dòng chọn), `Space gb` / `Space gB` blame dòng / cả file. Phím chép: `Space yf` / `Space yp` chép đường dẫn kèm dòng (`src/app.ts#L42`), visual `Space cc` chép vùng chọn thành khối code Markdown kèm tên file. Vùng vừa yank nháy sáng. Bảng phím ở [config/nvim/README.md](config/nvim/README.md). [#31]
- Ba plugin Neovim cho việc đọc code: nhãn `TODO` / `FIXME` được tô màu và tìm bằng `Space ft`, nhảy giữa các nhãn bằng `]n` / `[n`; ô màu hiện cạnh giá trị màu và class Tailwind; `Space gl` / `Space gL` chép hoặc mở link GitHub của dòng đang đứng. Phím đầy đủ ở [config/nvim/README.md](config/nvim/README.md). [#28]
- Hai hàm fish: `wt` chọn worktree của repo hiện tại bằng fzf rồi `cd` vào, `cpwd` chép đường dẫn thư mục hiện tại vào clipboard. [#27]
- [docs/shell.md](docs/shell.md) có bảng các hàm fish và mục về mise: fish và zsh bật mise theo hai cơ chế khác nhau. [#27]
- Cấu hình `lazygit` ([config/lazygit/config.yml](config/lazygit/config.yml)): màu Rose Pine như tmux và Neovim, icon Nerd Font, diff đi qua `delta`, không tự fetch, và `<c-n>` ở bảng Files soạn commit bằng `cz`. Đường dẫn cấu hình do `LG_CONFIG_FILE` đặt trong fish và `.zshenv`, vì lazygit trên macOS không đọc `~/.config`. [#26]
- Phím tmux: `prefix G` mở lazygit trong popup, `prefix O` mở thư mục của pane bằng Finder, `prefix e` đóng mọi pane khác (hỏi lại trước). [#26]
- [docs/shell.md](docs/shell.md) có mục tmux: bảng phím của repo, phím của plugin, và các phím `Alt` do `tmux-tilish` chiếm. [#26]
- [docs/git.md](docs/git.md): bố cục cấu hình git trong repo, bảng alias, lệnh `cz`, phần diff và merge. [#25]
- Alias git mới: `git ba` / `bm` / `bn` (liệt kê nhánh), `git hist` (graph mọi nhánh), `git open` (mở repo trên GitHub), và `git unmerged` / `edit-unmerged` / `add-unmerged` cho lúc merge đang xung đột. [#25]
- `cz` (commitizen) trong `Brewfile` và `.cz.toml` ở gốc repo: `cz c` hỏi loại, khu vực, mô tả rồi ghép thành commit message; chọn loại bằng một phím, commit bị hook chặn thì lần sau hỏi dùng lại message vừa gõ. `cz check -m "<message>"` kiểm message gõ tay. [#24]

### Đổi

- LSP trong Neovim bớt làm phiền: `lua_ls` không còn hiện hộp thoại hỏi "configure your work environment" khi gặp chữ như `love.` hay `ngx.`; `cssls` không còn cảnh báo khối CSS / SCSS / Less rỗng (các lỗi khác vẫn báo). [#32]
- Float của Neovim trước đây không viền (hover `K`, popup gitsigns, Mason) nay có viền `single`, cùng kiểu với các float NvChad vẽ sẵn. [#31]
- Cấu hình LSP của Neovim tách theo server: `lua/configs/lspconfig.lua` chỉ còn phần dùng chung, mỗi server một file `after/lsp/<tên>.lua`. Hành vi không đổi. [#29]
- mise đọc `.nvmrc` và `.node-version` của từng project, nên node theo bản project ghi thay vì bản `latest` toàn cục. Project ghi bản chưa cài thì lần đầu vào đó mise tự tải. [#27]
- Commit message của repo theo [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/): `feat(nvim): add C# support` thay cho `nvim: add C# support`; gói và runtime dùng loại `build`. Quy ước đầy đủ ở [AGENTS.md](AGENTS.md); lịch sử cũ giữ nguyên, không sửa lại. [#24]

### Sửa

- Neovim trong tmux in comment nghiêng và gạch chân cong có màu dưới lỗi LSP: `TERM` trong pane đổi từ `screen-256color` (không hỗ trợ hai thứ đó) sang `tmux-256color`. Chỉ pane mở sau khi nạp lại cấu hình mới nhận; gạch chân cong cần terminal ngoài là Ghostty, xem [docs/shell.md](docs/shell.md). [#30]
- `git ci` trước đây luôn lỗi (`'checkin' is not a git command`), nay là `git commit`. [#25]

## 2026-11-13

### Thêm

- SQL Server 2022 trong `docker/docker-compose.yml`: profile `mssql`, cổng 1433, container `mssql-dev`, volume `mssql-data`; mật khẩu `sa` lấy từ biến `MSSQL_SA_PASSWORD`, không có mặc định. [#23]
- `CHANGELOG.md` (file này) và `docs/specs/` để viết spec trước khi làm việc lớn; spec đầu tiên là [SQL Server trên VM Lima](docs/specs/0001-lima-mssql.md). [#22]

### Đổi

- README gọn lại: phần Neovim, Docker và Lima, Linux, Shell và SSH chuyển sang `docs/`. [#22]
- Ghostty mở cửa sổ phóng to sẵn, font JetBrains Mono NL 14, padding theo màu viền, Option trái làm Alt, copy khi chọn, khôi phục cửa sổ, quick terminal bằng Option+`` ` ``. [#21]

### Bỏ

- Ghostty: `TERM=xterm-256color` và keybind backspace; `xterm-ghostty` đã khớp phím và có truecolor. [#21]

## 2026-11-08

### Thêm

- `config/nvim/README.md`: cách dùng Neovim hằng ngày (phím tắt cho file, LSP, terminal, debug; quy trình C#), thay bản mẫu của NvChad. [#20]

## 2026-11-05

### Thêm

- C# trong Neovim: LSP `roslyn.nvim` (có Razor), debug bằng `netcoredbg`, lệnh `:Scaffold` sinh controller, view, Razor Pages, Blazor, Minimal API từ model đang đứng. Công cụ cài bằng mise. [#19]

## 2026-10-31

### Thêm

- fish nạp khoá SSH từ Keychain một lần cho mỗi agent (macOS), để ký commit không hỏi lại passphrase sau khi khởi động máy. [#18]
- `navi` cho phím `prefix C-g` của tmux. [#14]
- Bước `./install.sh odoo`: OdooLS và typeshed ghim bản kèm sha256, bản cũ giữ lại bên cạnh. [#9]
- `lima/dev.yaml` và bước `./install.sh lima`; `scripts/docker-clean.sh`; hadolint trong CI; `dive`, `lazydocker`, `oha`; mặc định SSH dùng chung `config/ssh/defaults.conf` (tự bật bằng tay). [#7]
- Theo dõi cấu hình `gh`, `zed`, `karabiner`, `.gitalias`; file `.link-each` để chỉ link từng file trong thư mục; `fastfetch`. [#8]
- Hỗ trợ Debian, Ubuntu, Pop!_OS: bước `apt` và `fonts`, `Aptfile`, `scripts/fonts.sh`, job CI `install-linux`. [#6]
- CI: shellcheck, shfmt, stylua, actionlint, gitleaks; dựng cấu hình trong HOME giả trên Ubuntu và macOS. [#5]
- `scripts/drift.sh` so máy với khai báo; bước `rust`; pnpm trong mise. [#3]
- Cấu hình zsh tối thiểu (`.zshenv`, `.zprofile`, `.zshrc`). [#2]
- `AGENTS.md` (CLAUDE.md trỏ tới) và mẫu mô tả PR. [68ad9d8]
- Secret: hook gitleaks, `scripts/secrets.sh` (1Password, sops + age), `docs/secrets.md`. [0b65058]
- `install.sh` chạy theo bước; `scripts/link.sh` symlink an toàn, đồ đang chiếm chỗ được chuyển vào `~/.dotfiles-backup/` thay vì xoá. [8577490]

### Đổi

- tmux: thanh trạng thái và viền pane theo Rose Pine, cùng bảng màu với Ghostty và Neovim. [#17]
- Agent được tự merge PR của mình khi đủ bốn điều kiện. [#4]
- Brewfile tách thành lõi, `devops`, `apps`; chọn nhóm bằng `DOT_PROFILES`. [#3]
- Cập nhật plugin Neovim. [#10] [4d6e2ed]
- Neovim thuần 0.12: `vim.pack` thay lazy.nvim, completion và snippet có sẵn thay nvim-cmp và LuaSnip; bỏ bản phân phối NvChad nhưng giữ giao diện và bộ phím. [cc6a6b8]
- mise chọn Java theo major (`temurin-21`, `temurin-25`) để `mise upgrade` tự lên bản vá. [ed2912c]
- Ansible role `dot` gọi `scripts/link.sh` thay vì xoá file đang chiếm chỗ. [8577490]

### Sửa

- `secrets.sh encrypt` / `edit` tìm `.sops.yaml` cạnh file và không để lại file `.enc` rỗng khi lỗi. [#16]
- `pkg-scan-docker` tìm thư mục `pkg-scanner` theo vị trí repo. [#15]
- `secrets.sh check` nhận đúng 1Password CLI đã đăng nhập qua app. [#13]
- clangd cài bằng Mason, máy mới có LSP C/C++. [#11]
- fish chỉ nạp tích hợp Kiro khi đang ở trong Kiro; `secrets.sh` đọc quyền file đúng trên Linux. [#6]
- Đường dẫn khả chuyển trong fish, git, tmux; zsh hết báo `fnm: command not found`. [#2]

### Bỏ

- tmux-powerline (ghi đè thanh trạng thái). [#17]
- Plugin tmux `atppuccin/tmux` (gõ sai tên, chưa bao giờ cài được). [#14]
- `ghostty` và `openkey` khỏi `Brewfile.apps`. [#12]
- Cấu hình WezTerm và Alacritty. [#8]
- `dump.sh` (thay bằng `drift.sh`). [#3]
- oh-my-zsh và fnm. [#2]

## 2026-10-30

### Thêm

- Neovim cho web, Odoo, Rust, Go, Python, Java và viết tài liệu: LSP, formatter (conform), debug (nvim-dap). [2a72f8f]
- `typst`, `mactex`, `skim` để viết Typst / LaTeX. [9231e6f]
- git: difftool `nvimdiff`, danh tính riêng cho `~/workspace/personal/`, thêm mẫu ignore toàn cục. [5e8f978]
- fish: alias `eza`, tích hợp shell của Kiro. [189c44e]
- mise: dotnet. [a2b5cfa]

## 2026-08-19

### Đổi

- Thêm và cập nhật plugin Neovim. [86b5493]

## 2026-08-18

### Thêm

- Cấu hình đầu tiên: Neovim (lazy.nvim), tmux, WezTerm, Docker Compose (Postgres, MongoDB, MySQL, Kafka, pkg-scanner), Brewfile. [332c1a0]

### Đổi

- Tên người dùng git. [1434707]

[#37]: https://github.com/phonglh-tvb/dot/pull/37
[#38]: https://github.com/phonglh-tvb/dot/pull/38
[#39]: https://github.com/phonglh-tvb/dot/pull/39
[#40]: https://github.com/phonglh-tvb/dot/pull/40
[#41]: https://github.com/phonglh-tvb/dot/pull/41
[#42]: https://github.com/phonglh-tvb/dot/pull/42
[#43]: https://github.com/phonglh-tvb/dot/pull/43
[#44]: https://github.com/phonglh-tvb/dot/pull/44
[#45]: https://github.com/phonglh-tvb/dot/pull/45
[#46]: https://github.com/phonglh-tvb/dot/pull/46
[#47]: https://github.com/phonglh-tvb/dot/pull/47
[#48]: https://github.com/phonglh-tvb/dot/pull/48
[#49]: https://github.com/phonglh-tvb/dot/pull/49
[#50]: https://github.com/phonglh-tvb/dot/pull/50
[#51]: https://github.com/phonglh-tvb/dot/pull/51
[#36]: https://github.com/phonglh-tvb/dot/pull/36
[#35]: https://github.com/phonglh-tvb/dot/pull/35
[#34]: https://github.com/phonglh-tvb/dot/pull/34
[#33]: https://github.com/phonglh-tvb/dot/pull/33
[#32]: https://github.com/phonglh-tvb/dot/pull/32
[#31]: https://github.com/phonglh-tvb/dot/pull/31
[#30]: https://github.com/phonglh-tvb/dot/pull/30
[#29]: https://github.com/phonglh-tvb/dot/pull/29
[#28]: https://github.com/phonglh-tvb/dot/pull/28
[#27]: https://github.com/phonglh-tvb/dot/pull/27
[#26]: https://github.com/phonglh-tvb/dot/pull/26
[#25]: https://github.com/phonglh-tvb/dot/pull/25
[#24]: https://github.com/phonglh-tvb/dot/pull/24
[#23]: https://github.com/phonglh-tvb/dot/pull/23
[#22]: https://github.com/phonglh-tvb/dot/pull/22
[#21]: https://github.com/phonglh-tvb/dot/pull/21
[#20]: https://github.com/phonglh-tvb/dot/pull/20
[#19]: https://github.com/phonglh-tvb/dot/pull/19
[#18]: https://github.com/phonglh-tvb/dot/pull/18
[#17]: https://github.com/phonglh-tvb/dot/pull/17
[#16]: https://github.com/phonglh-tvb/dot/pull/16
[#15]: https://github.com/phonglh-tvb/dot/pull/15
[#14]: https://github.com/phonglh-tvb/dot/pull/14
[#13]: https://github.com/phonglh-tvb/dot/pull/13
[#12]: https://github.com/phonglh-tvb/dot/pull/12
[#11]: https://github.com/phonglh-tvb/dot/pull/11
[#10]: https://github.com/phonglh-tvb/dot/pull/10
[#9]: https://github.com/phonglh-tvb/dot/pull/9
[#8]: https://github.com/phonglh-tvb/dot/pull/8
[#7]: https://github.com/phonglh-tvb/dot/pull/7
[#6]: https://github.com/phonglh-tvb/dot/pull/6
[#5]: https://github.com/phonglh-tvb/dot/pull/5
[#4]: https://github.com/phonglh-tvb/dot/pull/4
[#3]: https://github.com/phonglh-tvb/dot/pull/3
[#2]: https://github.com/phonglh-tvb/dot/pull/2
[68ad9d8]: https://github.com/phonglh-tvb/dot/commit/68ad9d8
[0b65058]: https://github.com/phonglh-tvb/dot/commit/0b65058
[8577490]: https://github.com/phonglh-tvb/dot/commit/8577490
[4d6e2ed]: https://github.com/phonglh-tvb/dot/commit/4d6e2ed
[cc6a6b8]: https://github.com/phonglh-tvb/dot/commit/cc6a6b8
[ed2912c]: https://github.com/phonglh-tvb/dot/commit/ed2912c
[2a72f8f]: https://github.com/phonglh-tvb/dot/commit/2a72f8f
[9231e6f]: https://github.com/phonglh-tvb/dot/commit/9231e6f
[5e8f978]: https://github.com/phonglh-tvb/dot/commit/5e8f978
[189c44e]: https://github.com/phonglh-tvb/dot/commit/189c44e
[a2b5cfa]: https://github.com/phonglh-tvb/dot/commit/a2b5cfa
[86b5493]: https://github.com/phonglh-tvb/dot/commit/86b5493
[332c1a0]: https://github.com/phonglh-tvb/dot/commit/332c1a0
[1434707]: https://github.com/phonglh-tvb/dot/commit/1434707
