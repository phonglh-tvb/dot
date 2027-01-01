# Git

Cấu hình git của repo này nằm ở ba file, link vào `~` bằng [scripts/link.sh](../scripts/link.sh):

| File trong repo | Link tới | Chứa gì |
|---|---|---|
| `config/.gitconfig` | `~/.gitconfig` | danh tính, ký commit, `delta` làm pager, difftool và mergetool `nvimdiff`, `[include]` ba file dưới |
| `config/.gitalias` | `~/.gitalias` | chỉ `[alias]`, tách riêng cho dễ đọc (bảng bên dưới) |
| `config/.gitignore_global` | `~/.gitignore_global` | thứ không bao giờ muốn commit ở bất kỳ repo nào |

Một file **không** nằm trong repo vì chứa thông tin riêng:

- `~/.ssh/allowed_signers` — khoá công khai dùng để xác minh commit đã ký. Xem [secrets.md](secrets.md).

## Alias

| Alias | Lệnh thật | Ghi chú |
|---|---|---|
| `git st` | `status` | |
| `git co` | `checkout` | |
| `git br` | `branch` | |
| `git ba` | `branch -a` | kể cả nhánh remote |
| `git bm` / `git bn` | `branch --merged` / `--no-merged` | nhánh đã / chưa merge vào HEAD, dùng khi dọn nhánh cũ |
| `git ci` / `git cm` | `commit` | `ci` trước đây trỏ vào `checkin` (không phải lệnh git) nên luôn lỗi |
| `git df` | `diff` | |
| `git cp` | `cherry-pick` | |
| `git lg` | `log --graph` một dòng mỗi commit | chỉ nhánh hiện tại |
| `git hist` | như `lg` nhưng `--all`, ngày tương đối | xem nhánh nào đang ở đâu so với `master` |
| `git open` | `gh browse` | mở repo trên GitHub; `git open -n` chỉ in URL, `git open <file>` mở đúng file |
| `git unmerged` | liệt kê file đang xung đột | |
| `git edit-unmerged` | mở các file đó bằng `$EDITOR` (mặc định `nvim`) | không có file nào thì chỉ in thông báo, không mở editor rỗng |
| `git add-unmerged` | `git add` các file đó | chạy sau khi đã sửa hết xung đột |

Cần alias mới thì sửa `config/.gitalias` rồi cập nhật bảng này. Alias dạng `!...` chạy bằng `sh`, nên viết cho shell POSIX (không dùng cú pháp riêng của fish hay bash).

## Commit message

Repo này và các repo đi theo quy ước [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/), soạn bằng `cz c` (commitizen). Quy ước đầy đủ — loại nào dùng khi nào, khu vực đặt tên thế nào — ở mục Commit và PR trong [AGENTS.md](../AGENTS.md); cấu hình các câu hỏi ở [.cz.toml](../.cz.toml).

```sh
cz c                       # hỏi loại, khu vực, mô tả rồi tạo commit
cz c --body-length-limit 72   # gập thân bài ở 72 cột
cz check -m "<message>"    # message gõ tay có đúng quy ước không
cz example                 # xem một message mẫu
```

**`git cz` không phải cách gọi ở đây.** Gói brew có đặt một binary `git-cz`, nhưng nó chỉ là cùng CLI nên
vẫn đòi subcommand: `git cz` in usage rồi thoát, `git cz -a` báo `Command is required`. Phải là
`git cz commit -a`, hoặc gọn hơn là `cz c -a`. (`git cz` dạng không cần subcommand là của bản npm
`commitizen` + adapter, không phải bản commitizen-tools trong `Brewfile`.) Cũng không vá được bằng alias
`cz = !cz commit`: git thử lệnh ngoài `git-cz` trước khi tra alias, nên binary luôn thắng.

`git cz --help` cũng không ra help mà ra `No manual entry for git-cz`, vì git hiểu đó là yêu cầu mở man
page. Dùng `cz commit --help`.

## Diff và merge

`delta` là pager cho mọi lệnh git (`core.pager`), có số dòng và `navigate = true` (dùng `n` / `N` để nhảy giữa các file trong diff).

```sh
git difftool            # mở diff trong nvim (-d), không hỏi xác nhận (difftool.prompt = false)
```

`merge.conflictstyle = diff3` nên khối xung đột hiện cả phiên bản gốc, không chỉ hai bên — sửa trực tiếp
trong file rồi `git add-unmerged` là xong.

Muốn xem ba phiên bản cạnh nhau thì dùng `git mergetool` (`merge.tool = nvimdiff`, bản có sẵn trong git).
Lệnh này mở nvim lần lượt cho từng file đang xung đột, không hỏi trước (`mergetool.prompt = false`), với bố
cục bốn cửa sổ; con trỏ nằm ở MERGED:

```
LOCAL (buffer 1, nhánh đang đứng) | BASE (2, tổ tiên chung) | REMOTE (3, nhánh merge vào)
MERGED (4, file thật, sửa ở đây)
```

| Trong nvim | Làm gì |
|---|---|
| `]c` / `[c` | nhảy tới chỗ khác nhau kế / trước; với khối xung đột là dòng `<<<<<<<` |
| `V/^>>>>>>>` Enter, rồi `:diffget 1` / `2` / `3` | chọn cả khối từ dòng `<<<<<<<` tới `>>>>>>>`, thay bằng bản LOCAL / BASE / REMOTE |
| sửa tay | khối diff3 đã có đủ ba bản: giữ phần cần, xoá các dòng `<<<<<<<` `\|\|\|\|\|\|\|` `=======` `>>>>>>>` |
| `:wqa` | lưu, git đánh dấu file đã giải quyết rồi mở file kế |
| `:cq` | bỏ dở file này, file giữ nguyên xung đột; còn file khác thì git hỏi có làm tiếp không |

Bốn chỗ dễ vấp:

- `:diffget` mà không chọn cả khối thì chỉ lấy một mẩu (vd. chỉ xoá dòng `<<<<<<<`), vì nvim chia khối
  xung đột thành nhiều đoạn khác nhau nhỏ.
- Gọi buffer bằng số, không bằng tên: nvim so tên với cả đường dẫn và trên macOS không phân biệt hoa
  thường, nên `:diffget RE` dễ khớp nhiều buffer (`E93: More than one match`).
- Git tin mã thoát của nvim: `:wqa` là file được tính đã giải quyết, kể cả khi còn sót dấu xung đột.
- Khi `git rebase` thì hai bên đổi chỗ: LOCAL là nhánh đang rebase lên, REMOTE là commit của bạn đang được
  áp lại.

Trong lazygit, phím `M` ở bảng Files có mục "Open external merge tool", cũng là `git mergetool`.

`mergetool.keepBackup = false`: không để lại file `<tên>.orig` (bản còn dấu xung đột) sau khi xong. File
đó không bị `.gitignore_global` bỏ qua, nên dễ lọt vào commit khi `git add -A`.

## lazygit

`lazygit` là giao diện TUI cho git: xem diff, stage từng dòng, rebase, xử lý xung đột. Mở bằng `lazygit`,
hoặc trong tmux là `prefix G` (popup 90% màn hình, mở đúng thư mục của pane — xem [shell.md](shell.md)).

Cấu hình ở `config/lazygit/config.yml`, chỉ ghi những khoá khác mặc định (`lazygit -c` in ra toàn bộ
cấu hình mặc định để tra):

| Khoá | Vì sao |
|---|---|
| `gui.theme.*` | Rose Pine cố định, cùng màu với Ghostty và Neovim lúc mặc định; không đổi theo lệnh `theme` ([docs/themes.md](themes.md)) |
| `gui.nerdFontsVersion: "3"` | không khai báo thì lazygit không vẽ icon dù font đã là Nerd Font |
| `git.diffRenderers` | mặc định diff đi qua `delta` như mọi lệnh git khác; `--{{colorScheme}}` thành `--dark` hay `--light` theo nền terminal, phần còn lại delta đọc từ mục `[delta]` của `~/.gitconfig`. Bấm `\|` để chuyển sang `difftastic` (xem bên dưới) |
| `git.autoFetch: false` | không tự fetch mỗi phút; fetch tay bằng phím `f` |
| `customCommands` | `<c-n>` ở bảng Files chạy `cz commit` để soạn commit theo Conventional Commits |

**Đọc diff khi review.** `delta` (mặc định) tô màu đầu ra của git, hợp để đọc thay đổi hằng ngày. Bấm `|` ở
lazygit để đổi sang `difftastic` (`difft`): nó so sánh theo cú pháp nên bỏ được nhiễu do đổi thụt lề, xuống
dòng hay di chuyển code, chỉ hiện phần logic thật sự đổi, hợp khi review refactor. Bấm `|` lần nữa để quay
lại delta. Stage từng dòng (`Enter` ở bảng Files) luôn dùng diff thường của git, nên không phụ thuộc renderer.
Ngoài lazygit, `git -c diff.external=difft diff` cho kết quả tương tự.

**Đường dẫn cấu hình không theo XDG.** Trên macOS lazygit đọc `~/Library/Application Support/lazygit`,
chỉ trên Linux mới là `~/.config/lazygit`. Vì vậy `config/fish/conf.d/lazygit.fish` và `config/.zshenv`
đặt biến `LG_CONFIG_FILE` trỏ thẳng vào file đã link, để cả hai hệ dùng chung một file:

```sh
echo $LG_CONFIG_FILE          # ~/.config/lazygit/config.yml
lazygit -cd                   # thư mục mặc định của hệ (nơi lazygit ghi state.yml)
```

Trạng thái của lazygit (`state.yml`, `github_pull_requests.json`) vẫn nằm ở thư mục mặc định đó, không
vào repo — nên `config/lazygit/` không cần `.link-each`.

Hai khoá hay muốn đổi mà cố ý **không** đặt, vì chúng đổi hành vi mặc định: `gui.mouseEvents: false`
(để chuột thuộc về tmux, chọn chữ bằng chuột như trong terminal) và `gui.scrollHeight` (mặc định cuộn
2 dòng một lần, khá chậm khi đọc diff dài).
