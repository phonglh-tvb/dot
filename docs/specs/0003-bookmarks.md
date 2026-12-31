# 0003: Script quản lý bookmark kỹ thuật

- **Trạng thái:** đã làm
- **Ngày:** 2027-01-01
- **PR:** #45
- **Liên quan:** [docs/bookmarks.md](../bookmarks.md), `scripts/bookmarks.sh`

## Bối cảnh

Bookmark kỹ thuật đang nằm trong trình duyệt, quản lý bằng tay: khó tìm, khó backup, khó mang sang máy khác, không có lịch sử thay đổi. Gợi ý đã đưa ra là một script duy nhất với năm chức năng: `add` (thêm vào đúng thư mục), `list`, `export` (HTML để backup), `sync` (cập nhật từ danh sách nguồn), `deduplicate`, để quản lý bằng Git / Markdown / YAML ngay trên Mac.

## Mục tiêu

- Một script `scripts/bookmarks.sh` với đúng năm chức năng trên; dữ liệu là văn bản thuần để `git diff` được.
- Chạy được trên macOS (bash 3.2, awk của BSD) và Linux (bash 5, mawk), theo quy ước script của repo.
- Không đưa dữ liệu cá nhân vào repo public này.

Ngoài phạm vi: đọc trực tiếp cơ sở dữ liệu của trình duyệt, đồng bộ hai chiều với trình duyệt, kiểm tra link chết.

## Thiết kế

- **Dữ liệu** là một file Markdown (`## Thư mục`, `- [Tiêu đề](url) — ghi chú`), mặc định `~/.config/bookmarks/bookmarks.md`, đổi bằng `BOOKMARKS_FILE`. Cố ý nằm ngoài repo: repo này public, còn danh sách bookmark là dữ liệu riêng. Muốn dùng Git thì `git init` ở thư mục đó hoặc đặt file trong một repo riêng tư.
- **Ghi an toàn:** mọi lệnh ghi đi qua file tạm cùng thư mục rồi `mv`, sau khi chép bản cũ sang `<file>.bak`.
- **Xử lý bằng awk** (không cần python / jq): `add` và `sync` cùng một hàm gộp, đọc file ba lượt (tập URL đã có, ứng viên, rồi ghi lại), chèn ứng viên vào cuối đúng thư mục và tạo thư mục thiếu ở cuối file.
- **Trùng URL:** so sau khi chuẩn hoá (bỏ `http`/`https`, hạ chữ thường phần scheme và tên miền, bỏ `/` cuối, `#fragment`, `utm_*`, `fbclid`, `gclid`). Giữ bản đầu tiên.
- **`sync`:** nguồn là file `.md`, file HTML xuất từ trình duyệt (Netscape), hoặc URL tới một trong hai; chỉ nhận `http(s)`. Không có đối số thì đọc danh sách ở `sources.txt`. Chỉ thêm, không bao giờ xoá.
- **`export`:** HTML Netscape, thư mục `A/B` thành thư mục lồng nhau (sắp theo từng cấp để `A` và `A/B` không tách đôi).

## Phương án đã cân nhắc

- **YAML:** ngăn nắp hơn nhưng bash 3.2 và awk không đọc được, phải thêm python / yq; Markdown đọc được cả trên GitHub và sửa tay không cần học cú pháp.
- **Để dữ liệu trong repo dotfiles:** tiện nhưng lộ danh sách bookmark ra public; đổi bằng `BOOKMARKS_FILE` nếu có repo riêng.
- **Đọc thẳng file bookmark của Safari / Chrome:** gắn chặt từng trình duyệt, định dạng nội bộ đổi theo phiên bản, và trình duyệt đang chạy giữ khoá file. File HTML export ổn định hơn và trình duyệt nào cũng có.
- **Một script nhiều lệnh con** (đúng gợi ý) thay vì năm script lẻ, để dùng chung phần đọc / ghi file.

## Đánh đổi và đường lui

- Mất thông tin riêng của trình duyệt (ngày thêm, favicon, thứ tự gốc); đổi lại là định dạng gọn, ổn định.
- Tiêu đề không giữ ngoặc vuông; URL có ngoặc tròn bị mã hoá `%28` `%29` (vẫn trỏ đúng trang).
- `add` không có `-t` sẽ gọi `curl` tới chính URL đó để lấy tiêu đề (tối đa 8 giây, lỗi thì dùng tên miền).
- Đường lui: không có gì ghi vào hệ thống ngoài file dữ liệu và `.bak`; gỡ script là xong, hoặc `git revert`.

## Kiểm chứng

46 phép kiểm trong HOME giả, chạy ở hai môi trường (macOS: bash 3.2 + awk BSD; Ubuntu 24.04 trong container: bash 5.2 + mawk): thêm / trùng / URL lạ, làm sạch tiêu đề và URL, chèn đúng thư mục, `list` (`-f`, `-q`, `--folders`, `--tsv`), `dedupe` (có và không `--dry-run`, chạy lại không đổi gì), `export` (đọc lại bằng parser HTML, thư mục lồng nhau đúng, mỗi thư mục mở một lần), `sync` từ `.md`, `.html`, `sources.txt` và URL `http`, chạy lần hai không thêm gì, `BOOKMARKS_FILE` tuỳ chỉnh và `.bak`. `bash -n`, `shellcheck`, `shfmt -d -i 2 -ci` sạch.

## Câu hỏi mở

- Đặt dữ liệu ở đâu lâu dài (repo riêng tư nào)? Hiện mặc định `~/.config/bookmarks/`.
- Có cần thêm kiểm tra link chết (`check`) hoặc mở bookmark bằng `fzf` thành lệnh riêng không?
