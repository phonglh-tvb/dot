# Bookmark kỹ thuật

`scripts/bookmarks.sh` quản lý bookmark bằng một file Markdown thay vì bấm tay trong trình duyệt: thêm đúng thư mục, tìm, gộp từ nơi khác, bỏ trùng, xuất HTML để backup hoặc nhập lại vào trình duyệt. Thiết kế và lý do ở [spec 0003](specs/0003-bookmarks.md).

## File dữ liệu

Mặc định `~/.config/bookmarks/bookmarks.md`, **ngoài** repo dotfiles này vì repo public. Đổi bằng biến `BOOKMARKS_FILE`. Muốn có lịch sử bằng Git thì `git init` trong thư mục đó (hoặc trỏ `BOOKMARKS_FILE` vào một repo riêng tư): mỗi lệnh ghi đều để bản trước ở `bookmarks.md.bak`, và file là văn bản thuần nên `git diff` đọc được.

```markdown
# Bookmarks

## Dev/Rust
- [The Rust Book](https://doc.rust-lang.org/book/) — sách chính thức

## Tools/CLI
- [jq manual](https://jqlang.github.io/jq/manual/)
```

Mỗi thư mục là dòng `## Tên`; thư mục con viết `A/B`. Mỗi bookmark là một dòng `- [Tiêu đề](url)`, ghi chú tuỳ chọn sau ` — `. Sửa tay thoải mái; script đọc lại đúng định dạng này.

## Lệnh

| Lệnh | Làm gì |
|---|---|
| `add <url> [-t tiêu đề] [-f thư mục] [-n ghi chú]` | thêm vào cuối thư mục (không có `-f` thì `Inbox`; thư mục chưa có thì tạo). Không có `-t` thì lấy `<title>` của trang, không lấy được thì dùng tên miền. URL đã có thì báo thư mục chứa nó và không thêm |
| `list [-f thư mục] [-q từ khoá]` | liệt kê, gom theo thư mục; `-f` và `-q` là tìm chuỗi con, không phân biệt hoa thường |
| `list --folders` / `list --tsv` | danh sách thư mục kèm số bookmark / dạng `thư mục<TAB>tiêu đề<TAB>url` để nối vào `fzf`, `awk`... |
| `export [-o file.html]` | xuất định dạng Netscape (Chrome, Safari, Firefox, Arc đều nhập được), thư mục `A/B` thành thư mục lồng nhau |
| `sync [nguồn...]` | gộp bookmark mới từ file `.md`, file `.html` xuất từ trình duyệt, hoặc URL tới một trong hai; chỉ nhận `http(s)`. Không có đối số thì đọc `sources.txt` cạnh file dữ liệu (mỗi dòng một nguồn, `#` là ghi chú, `~/` được) hoặc `$BOOKMARKS_SOURCES` |
| `dedupe [--dry-run]` | bỏ URL trùng, giữ bản đầu tiên; `--dry-run` chỉ in những dòng sẽ bỏ |
| `path` | in đường dẫn file dữ liệu |

Hai URL được coi là một nếu chỉ khác `http` / `https`, chữ hoa thường của tên miền, dấu `/` cuối, `#fragment`, hoặc tham số theo dõi `utm_*`, `fbclid`, `gclid`. `add` và `sync` tự bỏ URL trùng, `dedupe` dành cho file đã có trùng sẵn (sửa tay, nhập từ nơi khác).

## Việc thường làm

```sh
scripts/bookmarks.sh add https://jqlang.github.io/jq/manual/ -f Tools/CLI
scripts/bookmarks.sh list -q rust
scripts/bookmarks.sh list --tsv | fzf --delimiter '\t' --with-nth 1,2 | cut -f3 | xargs open   # tìm rồi mở
scripts/bookmarks.sh sync ~/Downloads/bookmarks.html   # nhập từ trình duyệt (Chrome: Bookmark Manager → Export)
scripts/bookmarks.sh export -o ~/Desktop/bookmarks-backup.html
```

## Giới hạn

- Chỉ đọc file HTML dạng Netscape (một thẻ mỗi dòng, như mọi trình duyệt xuất); thư mục gốc của trình duyệt (`Bookmarks bar`...) thành tiền tố của đường dẫn thư mục.
- Tiêu đề không giữ ngoặc vuông (`[` `]` đổi thành `(` `)`); URL có dấu cách hay ngoặc tròn được mã hoá `%20` `%28` `%29`.
- `sync` không xoá gì: bookmark đã bỏ ở nguồn vẫn nằm trong file dữ liệu.
