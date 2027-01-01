# Hướng dẫn cho AI agent

Repo dotfiles cá nhân, **public** trên GitHub (`phonglh-tvb/dot`), nhánh chính `master`. Đọc [README.md](README.md) trước để biết bố cục; file này nói *cách làm việc* ở đây. Người dùng nói tiếng Việt: trả lời và viết tài liệu bằng tiếng Việt, commit bằng tiếng Anh (xem mục Commit và PR).

## Quy tắc không được phá

1. **Không đưa giá trị secret vào repo**: token, key, mật khẩu, `.env`, khoá riêng, kể cả file đã mã hoá `*.enc.*`. Repo chỉ chứa công cụ và tham chiếu (`op://...`). Commit message và mô tả PR cũng công khai, nên cũng không chứa gì nhạy cảm. Xem [docs/secrets.md](docs/secrets.md).
2. **Không né các lớp kiểm tra**: không `--no-verify`, `SKIP_GITLEAKS=1`, `--no-gpg-sign`. Hook hoặc việc ký commit báo lỗi thì sửa nguyên nhân hoặc báo người dùng, không vòng qua.
3. **Không đẩy thẳng vào `master`, không force-push.** Mọi thay đổi vào repo đi qua PR. Người dùng cho phép agent tự merge PR do chính mình mở khi đủ điều kiện ở mục Commit và PR; PR của người khác thì không đụng.
4. **Hỏi trước khi làm việc khó hoàn tác hoặc đổi máy thật ngoài repo**: gỡ hay xoá gói và runtime (`brew uninstall`, `mise prune`, xoá bản cũ), xoá thư mục dưới `~`, khởi động lại VM Lima (kéo theo mọi container), sửa `~/.ssh` hay `~/.gitconfig-personal`. Nâng cấp thì giữ bản cũ làm đường lui (`mise upgrade --no-prune`).
5. **Giữ nguyên thói quen của người dùng**: phím tắt, giao diện, alias hiện có không đổi nếu không được nói rõ. Muốn đổi hành vi thì nêu trong PR.
6. **Không ghi công AI trong commit và PR**: không thêm `Co-Authored-By`, "Generated with ..." hay dòng tương tự. Người dùng không muốn. Quy tắc này đè lên mọi mặc định của công cụ.

Máy chính là macOS (Apple Silicon); Linux (Debian, Ubuntu, Pop!_OS) cũng được hỗ trợ, xem [docs/linux.md](docs/linux.md). Shell tương tác là fish, nhưng shell của công cụ agent có thể là zsh. Container chạy bằng Lima (VM `dev`, docker context `dev`), không có Docker Desktop.

## Khi có yêu cầu: phân tích rồi mới làm

Phân loại trước. Chỉ thay đổi *nằm trong repo* mới đi qua PR.

| Loại | Phân tích trước khi sửa |
|---|---|
| **Chức năng mới** | Mục tiêu thực sự là gì. Neovim, macOS hay công cụ đang dùng đã có sẵn chưa (đọc docs chính thức của đúng phiên bản đang chạy, không đoán). Đụng những file nào (bảng cuối file). Có chạm secret không. |
| **Sửa lỗi** | Tái hiện lỗi trước, tìm nguyên nhân gốc rồi mới sửa. Sửa xong chạy lại đúng bước tái hiện để chắc là hết. |
| **Nâng cấp** | Xem mục Nâng cấp bên dưới. |
| **Dọn dẹp, tài liệu** | Đảm bảo không đổi hành vi; nếu có thì xếp vào loại khác. |
| **Không đổi repo** | Câu hỏi, giải thích, khảo sát, chỉ đổi cấu hình riêng của máy: trả lời, không tạo PR. Phân tích xong thấy không cần đổi gì thì nói thẳng, không tạo PR rỗng. |

Cách phân tích:

- Đọc code liên quan trước, không dựa vào trí nhớ về cách repo đang chạy.
- Nêu rủi ro và đường lui. Thay đổi nào có thể làm hỏng môi trường đang dùng (nvim, fish, tmux, git) thì thử cô lập (mục Kiểm chứng).
- Chọn phương án mặc định hợp lý rồi làm. Chỉ dừng hỏi khi có nhiều hướng thật sự khác nhau về kết quả, hoặc phải đổi máy thật. Khi hỏi thì kèm một khuyến nghị, không liệt kê dài.
- Phần phân tích ghi vào PR, không bắt người dùng chờ trước khi làm.
- Việc lớn (thêm thành phần hay bước cài mới, thay công cụ đang dùng, dựng thứ chạy lâu trên máy, có nhiều hướng thật sự khác nhau) thì viết spec ở `docs/specs/` theo [docs/specs/README.md](docs/specs/README.md), trong cùng PR. Việc nhỏ thì phần phân tích trong PR là đủ.

## Làm trên nhánh riêng, trong worktree

`~/.config/<tên>` là symlink vào checkout chính của repo này. `git checkout <nhánh>` ở đó sẽ đổi ngay cấu hình đang chạy của người dùng. Vì vậy checkout chính luôn ở `master`, còn mỗi việc làm trong một worktree:

```sh
git fetch origin
git worktree add --no-track ../dot-<slug> -b <loại>/<slug> origin/master
```

Tên nhánh: `feat/`, `fix/`, `upgrade/`, `docs/`, `chore/` rồi tới mô tả ngắn; tiền tố nhánh không phải loại commit (nhánh `upgrade/brew` thì commit là `build(brew): ...`). Một PR một việc; việc phụ thuộc nhau thì chia PR nhỏ và nêu thứ tự merge. Nhánh PR cần theo kịp `master` (xung đột, hoặc PR khác vừa merge): merge `origin/master` vào nhánh, không rebase rồi force-push. Sau khi PR đã merge: `git worktree remove ../dot-<slug>`. Hàm fish `wt` liệt kê worktree đang có rồi `cd` vào cái được chọn.

## Kiểm chứng

Ghi lại lệnh đã chạy và kết quả thật vào PR. Chưa kiểm được gì thì ghi "chưa kiểm", không viết như đã xong.

| Sửa gì | Kiểm bằng |
|---|---|
| Script shell (`*.sh`, `.githooks/`) | `bash -n`, `shellcheck`, `shfmt -d -i 2 -ci` (CI chạy đúng ba lệnh này; các công cụ nằm trong Brewfile). Chú ý: công cụ agent có thể chạy zsh, nên biến chứa nhiều file thì dùng mảng hay bọc `bash -c`, vì zsh không tự tách từ. Viết cho bash 3.2 của macOS (không `mapfile`, `${var,,}`, mảng kết hợp). Script ghi vào `~` thì chạy thử với `HOME=$(mktemp -d)`. Chạy lần hai phải vô hại (idempotent). Hàm `usage` của script in dòng đầu file bằng `sed -n 'a,bp'`: thêm hay bớt dòng ghi chú ở đầu thì sửa lại khoảng dòng đó. |
| Neovim (`config/nvim`) | Không thử trên `~/.config/nvim` thật. Dùng `NVIM_APPNAME=nvim-test` với `~/.config/nvim-test` là symlink tạm tới `config/nvim` của worktree, rồi `nvim --headless` và `:checkhealth vim.deprecated`. Dữ liệu tách theo `NVIM_APPNAME` nên plugin cài lại từ lockfile (mạng chậm, cần kiên nhẫn). Xong thì xoá config, data, state, cache của `nvim-test`. Format Lua bằng `stylua config/nvim` theo `stylua.toml` (CI chạy `stylua --check`); bảng cần giữ xếp hàng thì thêm `-- stylua: ignore` phía trên. Sau khi format, so bytecode trước/sau nếu muốn chắc không đổi hành vi. `mappings.lua` được `init.lua` nạp trong `vim.schedule` nên bản `--headless` thoát trước khi nó chạy: muốn kiểm phím thì thêm `-c 'lua require "mappings"'`. Đổi cấu hình LSP thì dump `vim.lsp.config[<tên>]` của mọi server ra file trước và sau rồi `diff` (in hàm thành `<fn>`, chuẩn hoá `--clientProcessId` của roslyn vì nó là PID); khác một server là dừng. |
| Brewfile*, Aptfile | `brew bundle check --file=<file>` cho từng file, rồi `scripts/drift.sh` (chỉ đọc) để thấy máy lệch khai báo ở đâu. Thêm một gói thì sửa tay đúng nhóm, giữ thứ tự theo tên ngắn. Không có lệnh ghi đè Brewfile từ máy. Gói chỉ có trên macOS thì thêm `if OS.mac?` cuối dòng (Brewfile là Ruby); formula từ tap bên thứ ba (`tap/tên`) thì thêm `trusted: true`, nếu không máy mới bị Homebrew 7 từ chối ("untrusted tap"); kiểm bottle Linux bằng `https://formulae.brew.sh/api/formula/<tên>.json` (`bottle.stable.files` có `x86_64_linux` / `all`). |
| `install.sh`, `scripts/link.sh` | `./install.sh --list`, `scripts/link.sh --dry-run` và `status`. Nhánh Linux: thử trong container cô lập, không đụng VM Lima đang chạy: `docker run --rm -v <worktree>:/repo:ro ubuntu:24.04 bash -c '...'` (HOME giả, stub `apt-get`/`brew` để xem tham số); apt và brew thật chạy ở job CI `install-linux`. |
| Dockerfile, `scripts/docker-clean.sh` | `hadolint <file>` (CI chạy; ngoại lệ có lý do ở `.hadolint.yaml`). Thử `docker-clean.sh` ở chế độ liệt kê trên docker thật (chỉ đọc); `--apply` chỉ thử bằng stub `docker` trong `PATH`, vì docker của người dùng chứa dữ liệu (Postgres, Mongo...). |
| `scripts/theme.sh`, `theme-palettes.tsv`, `configs/theme.lua` | `scripts/theme.sh` ghi vào iTerm thật và gửi mã escape vào tty của các phiên đang mở, nên khi thử **luôn** đặt `HOME`, `THEME_STATE`, `THEME_ITERM_DIR` vào thư mục tạm **và** `THEME_TTY` vào một tty không tồn tại (`THEME_NO_ITERM=1` thì bỏ qua iTerm nhưng cũng không ghi profile); bỏ sót là chạm vào cửa sổ iTerm của người dùng. Kiểm: plist sinh ra qua `plutil -lint` và so từng màu với file `.itermcolors` gốc; thêm theme thì so `Normal.bg` của Neovim (`NVIM_APPNAME=nvim-test`, `THEME_STATE` trỏ vào file tạm) với cột `bg` của bảng; thử trên iTerm thật bằng cửa sổ mở với `command "/bin/sleep N"` (thoát là tự đóng; cửa sổ mở shell thường bị `close` để lại khung rỗng không đóng được). Đọc lại màu phiên bằng AppleScript `background color of session`. awk của macOS không có `strtonum`, bash 3.2 không có mảng rỗng an toàn |
| `config/tmux/tmux.conf`, `config/lazygit/` | Nạp trong một server riêng, không đụng session đang chạy: `tmux -L thu -f config/tmux/tmux.conf new-session -d -x 80 -y 24` rồi `tmux -L thu list-keys -T prefix`, xong `tmux -L thu kill-server`. So `list-keys` trước / sau để chắc không đè phím nào (plugin nạp ở dòng `run .../tpm` nên gán phím **sau** mọi dòng phía trên và thắng; phím phải thắng plugin thì đặt dưới dòng đó, như `M-h/j/k/l`). lazygit: `lazygit -c` in cấu hình mặc định để tra tên khoá — khoá sai bị **bỏ qua im lặng**, nên đối chiếu từng khoá; `lazygit -cd` cho biết thư mục cấu hình của hệ. |
| `lima/dev.yaml`, bước `lima` | `limactl validate lima/dev.yaml`; bước `lima` thử bằng stub `limactl`/`docker`. Không tạo, dừng hay khởi động lại VM `dev` đang chạy. |
| Hook, secret | `scripts/secrets.sh scan`. Thử hook trong repo nháp với token **giả**, không bao giờ dùng secret thật. |
| `.cz.toml` | `cz example`, `cz schema`, `cz check -m "<message>"` cho cả message đúng và sai. Thử luồng hỏi đáp bằng `cz c --dry-run` trong **repo nháp** (`git init` ở thư mục tạm), không commit thử vào repo thật. |
| Tài liệu | Chạy thử các lệnh trong đó. Link tương đối phải trỏ tới file có thật; link trong `docs/` tính từ thư mục `docs/`. |

Mọi PR: đọc lại `git diff --stat`, `scripts/secrets.sh scan`, thêm dòng vào `CHANGELOG.md`, và cập nhật README hoặc file `docs/` liên quan khi đổi bố cục, bước cài hay lệnh.

## Nâng cấp

Phạm vi: Homebrew (`brew outdated`), runtime mise (`mise outdated`), plugin Neovim (`vim.pack.update()` rồi commit `nvim-pack-lock.json`), công cụ Mason (`:MasonToolsUpdateSync`), parser treesitter, OdooLS (đổi `VERSION` và sha256 trong `scripts/odoo-ls.sh` theo trường `digest` của trang release `odoo/odoo-ls`; đọc ghi chú và `config_schema.json` của release, rồi đối chiếu khoá trong `odools.toml` đang dùng), npm global.

- Đọc release notes và breaking changes của bản mới ở nguồn chính thức, nhất là bản major. Không dựa vào trí nhớ về phiên bản.
- Mỗi PR một nhóm (brew, plugin nvim, runtime mise...). PR ghi bảng *cũ → mới* và đã kiểm gì.
- Sau nâng cấp, kiểm những thứ hay hỏng:
  - Python đổi bản minor: gói Mason cài bằng pip (`debugpy`, `clang-format`) hỏng, cài lại bằng `:MasonInstall --force debugpy clang-format`.
  - Node đổi bản: npm global gắn với từng bản node nên biến mất; so `npm ls -g --depth=0` của bản cũ với bản mới rồi cài lại.
  - Neovim: `:checkhealth vim.deprecated` phải sạch.
- `config/mise/config.toml` dùng `latest` hoặc chọn theo major (vd. `temurin-21`) để `mise upgrade` tự lên bản vá. Plugin Neovim ghim bằng lockfile, không ghim ở nơi khác.

## Commit và PR

- **Commit:** tiếng Anh, theo [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/): `<loại>(<khu vực>): <việc làm, động từ nguyên mẫu>`, ví dụ `feat(nvim): add C# support`, `build(mise): add dotnet`, `docs(readme): split the layout section`. Khu vực là phần đang sửa (`nvim`, `fish`, `tmux`, `brew`, `mise`, `docker`, `install`, `ci`...), không rõ thì bỏ trống. Loại chọn trong danh sách của cz: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`; thêm hay nâng cấp gói và runtime (`Brewfile*`, `Aptfile`, `config/mise`) là `build`. Breaking change thì `feat(fish)!: ...` kèm footer `BREAKING CHANGE:`. Soạn bằng `cz c` (commitizen hỏi từng bước theo [.cz.toml](.cz.toml)); gõ tay cũng được, kiểm bằng `cz check -m "<message>"`. Thân bài giải thích *vì sao*, gập ở 72 cột (`cz c --body-length-limit 72` gập hộ). Mỗi commit một ý. Commit tự ký SSH. Không thêm dòng ghi công AI (quy tắc 6). Lịch sử trước 2026-11-15 còn ở dạng cũ `<khu vực>: <việc làm>`, không sửa lại.
- **CHANGELOG:** PR đổi thứ người dùng thấy (cấu hình, gói, bước cài, script, tài liệu) thêm dòng tiếng Việt vào [CHANGELOG.md](CHANGELOG.md) dưới ngày hôm nay (`## YYYY-MM-DD`, ngày mới nhất ở trên), đúng nhóm Thêm / Đổi / Sửa / Bỏ. Viết điều người dùng nhận được, không chép commit message; cuối dòng là `[#<số PR>]`, thêm định nghĩa link ở cuối file. Số PR có sau khi tạo PR, nên thêm dòng bằng một commit tiếp trên cùng nhánh. PR chỉ đụng CI hay quy trình nội bộ thì không cần.
- **Đẩy:** `git push -u origin HEAD` (hook pre-push chạy gitleaks).
- **Tạo PR:** trước đó `gh auth status`: tài khoản đang active phải là chủ remote (`phonglh-tvb`); sai thì báo người dùng, đừng tự `gh auth switch`. Rồi `gh pr create --base master --title "<như commit>" --body-file <file>`, nội dung theo [.github/pull_request_template.md](.github/pull_request_template.md), tiếng Việt, không thêm dòng "Generated with ...".
- **Merge:** tự merge (`gh pr merge --squash`) khi đủ cả bốn điều kiện: (1) PR đúng việc người dùng đã yêu cầu hoặc duyệt; (2) phần Kiểm chứng đã chạy và ghi thật, cái chưa kiểm được thì nói rõ; (3) gitleaks sạch, CI xanh (`gh pr checks`; chờ chạy xong, không merge khi còn đang chạy) và GitHub báo `MERGEABLE` / `CLEAN`; (4) PR không có câu hỏi chặn (câu hỏi không chặn thì để ở mục "Cần bạn quyết"). Thiếu một điều kiện thì dừng và báo người dùng. Không dùng `--admin`, không xoá nhánh remote khi chưa được nói. Merge xong thì `git worktree remove`, rồi báo link và kết quả.
- **Sau khi merge:** máy chỉ nhận thay đổi khi `git pull` ở checkout chính (vì symlink). Không tự `git pull` ở đó hay chạy `scripts/link.sh` trên máy thật khi chưa được nói, vì chúng đổi cấu hình đang chạy; ghi trong PR và báo lại những lệnh cần chạy (`./install.sh nvim`, `scripts/link.sh`...).

## Muốn đổi X thì sửa ở đâu

| Việc | File |
|---|---|
| Thêm gói Homebrew hay ứng dụng | `Brewfile` (công cụ dòng lệnh), `Brewfile.devops` (cloud, k8s, giám sát), `Brewfile.apps` (ứng dụng đồ hoạ, font; chỉ macOS) |
| Thêm gói hệ thống trên Linux | `Aptfile` |
| Thêm runtime hoặc đổi phiên bản | `config/mise/config.toml` |
| Thêm cấu hình cho một công cụ | `config/<tên>/`, rồi `scripts/link.sh`. Mục nào bắt đầu bằng `.` thì link vào `~/<tên>`, còn lại vào `~/.config/<tên>`. Thư mục đích còn chứa thứ không được vào repo (token, cơ sở dữ liệu) thì đặt file `.link-each` vào `config/<tên>/` để chỉ link từng file; đừng link nguyên thư mục như `~/.config/gh`. Trước khi chép một file cấu hình vào repo public, đọc hết nó tìm token, key, host riêng |
| Plugin Neovim | `config/nvim/lua/plugins.lua` (`vim.pack.add`), cấu hình ở `lua/configs/`, rồi cập nhật `nvim-pack-lock.json` |
| LSP, formatter, debugger | `lua/configs/tools.lua` (Mason), `lspconfig.lua` (phần dùng chung: danh sách server, cấu hình `"*"`, `LspAttach`), `after/lsp/<tên>.lua` (từng server), `conform.lua`, `dap.lua` |
| OdooLS (binary, typeshed, bản) | `scripts/odoo-ls.sh` (không qua Mason: Mason không có OdooLS); cách gắn vào nvim ở `lspconfig.lua` |
| C# / .NET trong Neovim | LSP `roslyn.nvim` (`plugins.lua`, settings ở `lspconfig.lua`), debug ở `dap.lua`, `:Scaffold` ở `lua/configs/scaffold.lua`. Công cụ (`roslyn-language-server`, `netcoredbg`, `dotnet-aspnet-codegenerator`) nằm trong `config/mise/config.toml`, không phải Mason, vì bản Mason cũ hoặc sai kiến trúc |
| Phím tắt Neovim | `lua/mappings.lua` (giữ bộ phím hiện có, không đè phím cũ nếu không được nói rõ), rồi cập nhật bảng phím trong `config/nvim/README.md` |
| Alias, hàm, biến fish | `config/fish/` (`conf.d/*.fish` tự nạp) |
| lazygit (giao diện, phím, diff) | `config/lazygit/config.yml`; đường dẫn cấu hình do `LG_CONFIG_FILE` đặt trong `config/fish/conf.d/lazygit.fish` và `config/.zshenv` (lazygit trên macOS không theo XDG). Phím mở lazygit trong tmux ở `config/tmux/tmux.conf`, bảng phím ở `docs/shell.md` |
| Zsh (shell của công cụ và IDE) | `config/.zshenv`, `.zprofile`, `.zshrc`: giữ tối thiểu, không oh-my-zsh. Thử bằng `ZDOTDIR=<worktree>/config zsh -l -i` trong môi trường sạch (`env -i`), không đè lên `~/.zshrc` thật |
| Git | `config/.gitconfig`, `config/.gitalias` (alias, nhớ cập nhật bảng trong `docs/git.md`), `config/.gitignore_global` |
| Quy ước commit, câu hỏi của `cz` | `.cz.toml` ở gốc repo; gói `commitizen` trong `Brewfile` |
| Bước cài mới | `install.sh`: thêm vào `STEPS` (đặt theo hệ điều hành ở đầu file), hàm `step_<tên>`, ghi chú đầu file, bảng trong README |
| Secret, hook | `scripts/secrets.sh`, `.githooks/`, `.gitleaks.toml`, `docs/secrets.md` |
| Database dev, quét gói | `docker/`, `ansible/` |
| VM Lima chạy Docker | `lima/dev.yaml` (chỉ là khuôn tạo VM; sửa không đổi VM đang chạy) |
| Dọn Docker | `scripts/docker-clean.sh` |
| Theme sáng / tối của iTerm và Neovim | `scripts/theme.sh` (trạng thái, profile iTerm), `scripts/theme-palettes.tsv` (bảng màu), `config/nvim/lua/configs/theme.lua` (plugin và setup từng theme), hàm fish `config/fish/functions/theme.fish`; cách dùng ở `docs/themes.md` |
| Quản lý bookmark | `scripts/bookmarks.sh` (dữ liệu nằm ngoài repo, mặc định `~/.config/bookmarks/`), cách dùng ở `docs/bookmarks.md` |
| Mặc định SSH dùng chung | `config/ssh/defaults.conf` (không bao giờ đưa host, IP, khoá vào repo) |
| Tài liệu theo mảng | `docs/neovim.md`, `docs/docker.md`, `docs/shell.md`, `docs/git.md`, `docs/linux.md`, `docs/secrets.md`. README chỉ giữ cài mới, mục lục tài liệu, bố cục và việc thường làm |
| Spec, lịch sử thay đổi | `docs/specs/` (số kế tiếp, thêm vào bảng trong `docs/specs/README.md`), `CHANGELOG.md` |

## Quy ước code

- Shell: `set -euo pipefail`, thông báo bằng tiếng Việt như các script hiện có, đầu file có ghi chú cách dùng.
- Lua: 2 dấu cách, tối đa 120 cột (`stylua.toml`), dùng API Neovim 0.12 (vd. `buf =` thay `buffer =`). Cái Neovim đã có sẵn thì dùng bản gốc, không thêm plugin.
- Chưa khoá cứng vào macOS nếu tránh được (`/opt/homebrew`, `pbcopy`, `open`): dùng `command -v` hay `uname` để chọn. Linux được CI kiểm trên Ubuntu (job `install-linux`).
- Comment giải thích *vì sao*, không nhắc lại code làm gì.

## Giữ file này đúng

Đổi quy ước, bố cục hay bước cài thì cập nhật file này, README và file `docs/` liên quan trong cùng PR. Chỉ ghi điều không đọc ra được từ code.
