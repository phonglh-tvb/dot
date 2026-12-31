#!/bin/bash
# Quản lý bookmark kỹ thuật bằng một file Markdown: dễ đọc, dễ diff, để vào Git riêng của bạn được.
#
#   scripts/bookmarks.sh add <url> [-t tiêu đề] [-f thư mục] [-n ghi chú]   thêm một trang (không có -f thì vào Inbox)
#   scripts/bookmarks.sh list [-f thư mục] [-q từ khoá] [--folders|--tsv]    liệt kê, gom theo thư mục
#   scripts/bookmarks.sh export [-o file.html]                               xuất HTML (Netscape) để backup hoặc nhập vào trình duyệt
#   scripts/bookmarks.sh sync [nguồn...]                                     gộp bookmark mới từ file .md / .html hoặc URL; không có đối số thì đọc sources.txt
#   scripts/bookmarks.sh dedupe [--dry-run]                                  bỏ URL trùng, giữ bản đầu tiên
#   scripts/bookmarks.sh path                                                in đường dẫn file dữ liệu
#
# File dữ liệu: $BOOKMARKS_FILE, mặc định ~/.config/bookmarks/bookmarks.md (cố ý nằm ngoài repo dotfiles public
# này). Mỗi thư mục là một dòng "## Tên" (viết "A/B" cho thư mục con), mỗi bookmark là "- [Tiêu đề](url) — ghi chú".
# Danh sách nguồn của sync: $BOOKMARKS_SOURCES, mặc định sources.txt cạnh file dữ liệu (mỗi dòng một đường dẫn
# hoặc URL, bỏ qua dòng trống và dòng bắt đầu bằng #). Mọi lệnh ghi đều để lại bản cũ ở <file>.bak.
# Hai URL coi là một nếu chỉ khác http/https, chữ hoa thường của tên miền, dấu / cuối, #fragment, tham số utm_*,
# fbclid, gclid.

set -euo pipefail

file="${BOOKMARKS_FILE:-$HOME/.config/bookmarks/bookmarks.md}"
sources_file="${BOOKMARKS_SOURCES:-$(dirname "$file")/sources.txt}"

die() {
  echo "lỗi: $*" >&2
  exit 1
}

usage() {
  sed -n '2,16p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

# ---------------------------------------------------------------- awk dùng chung
AWK_COMMON='
function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t\r]+$/, "", s); return s }
function norm(u,   q, base, query, n, parts, i, keep) {
  sub(/#.*$/, "", u)
  q = index(u, "?")
  if (q > 0) { base = substr(u, 1, q - 1); query = substr(u, q + 1) } else { base = u; query = "" }
  if (match(base, /^[A-Za-z][A-Za-z0-9+.-]*:\/\/[^\/]*/)) base = tolower(substr(base, 1, RLENGTH)) substr(base, RLENGTH + 1)
  sub(/^https?:/, "", base)
  sub(/\/+$/, "", base)
  if (query != "") {
    n = split(query, parts, "&"); keep = ""
    for (i = 1; i <= n; i++) {
      if (parts[i] == "" || parts[i] ~ /^(utm_[A-Za-z0-9_]+|fbclid|gclid)(=|$)/) continue
      keep = keep (keep == "" ? "" : "&") parts[i]
    }
    if (keep != "") base = base "?" keep
  }
  return base
}
# "- [tiêu đề](url) — ghi chú" -> t_title, t_url, t_note
function parse_entry(line,   i, rest, j) {
  if (substr(line, 1, 3) != "- [") return 0
  i = index(line, "](")
  if (i == 0) return 0
  rest = substr(line, i + 2)
  j = index(rest, ")")
  if (j == 0) return 0
  t_title = substr(line, 4, i - 4)
  t_url = substr(rest, 1, j - 1)
  t_note = substr(rest, j + 1)
  sub(/^ — /, "", t_note)
  t_note = trim(t_note)
  return 1
}
function pad(n,   s, i) { s = ""; for (i = 0; i < n; i++) s = s "    "; return s }
'

# ---------------------------------------------------------------- tiện ích
need_store() {
  [ -f "$file" ] || die "chưa có file bookmark ($file); thêm bằng: scripts/bookmarks.sh add <url>"
}

init_store() {
  [ -f "$file" ] && return 0
  mkdir -p "$(dirname "$file")"
  printf '# Bookmarks\n' >"$file"
}

# Ghi đè file dữ liệu bằng nội dung của $1, để lại bản cũ ở .bak
replace_store() {
  cp -p "$file" "$file.bak"
  mv "$1" "$file"
}

# Làm sạch một trường để nằm gọn trong một dòng Markdown / TSV
clean_field() {
  printf '%s' "$1" | tr '\t\r\n' '   ' | sed 's/^ *//; s/ *$//'
}

clean_title() {
  clean_field "$1" | tr '[]' '()'
}

clean_folder() {
  local f
  f="$(clean_field "$1" | sed 's#//*#/#g; s#^/##; s#/$##')"
  printf '%s' "${f:-Inbox}"
}

clean_url() {
  printf '%s' "$1" | sed 's/ /%20/g; s/(/%28/g; s/)/%29/g'
}

fetch_title() {
  command -v curl >/dev/null 2>&1 || return 0
  { curl -fsSL --max-time 8 -A 'Mozilla/5.0' "$1" 2>/dev/null || true; } |
    head -c 300000 | tr '\n\r\t' '   ' |
    sed -n 's/.*<[Tt][Ii][Tt][Ll][Ee][^>]*>\([^<]*\)<\/[Tt][Ii][Tt][Ll][Ee]>.*/\1/p' |
    sed 's/&amp;/\&/g; s/&lt;/</g; s/&gt;/>/g; s/&quot;/"/g; s/&#39;/'"'"'/g' | tr -s ' ' | head -n 1 || true
}

# ---------------------------------------------------------------- gộp ứng viên vào file dữ liệu
# $1: file TSV "thư mục<TAB>tiêu đề<TAB>url<TAB>ghi chú". Bỏ URL đã có (kể cả trùng trong chính $1), chèn phần
# còn lại vào cuối đúng thư mục (thư mục chưa có thì tạo ở cuối file). In "ADDED=n SKIPPED=m" ra stdout.
merge_candidates() {
  local cands="$1" tmp stats
  tmp="$(mktemp "$file.XXXXXX")"
  stats="$(mktemp)"
  awk "$AWK_COMMON"'
    function flush(   k) { for (k = 0; k < blanks; k++) print ""; blanks = 0 }
    function emit(fold,   k) { for (k = 1; k <= nc[fold]; k++) print ent[fold, k]; done[fold] = 1 }
    FNR == 1 { fileno++ }
    fileno == 1 {
      if ($0 !~ /^## / && parse_entry($0)) seen[norm(t_url)] = 1
      next
    }
    fileno == 2 {
      split($0, f, "\t")
      key = norm(f[3])
      if (key in seen) { skipped++; next }
      seen[key] = 1
      fold = f[1]
      if (!(fold in nc)) { order[++nf] = fold; nc[fold] = 0 }
      nc[fold]++
      line = "- [" f[2] "](" f[3] ")"
      if (f[4] != "") line = line " — " f[4]
      ent[fold, nc[fold]] = line
      added++
      next
    }
    {
      if ($0 ~ /^## /) {
        if (infold != "" && (infold in nc) && !(infold in done)) emit(infold)
        flush()
        infold = trim(substr($0, 4))
        print
        next
      }
      if ($0 ~ /^[ \t]*$/) { blanks++; next }
      flush()
      print
    }
    END {
      if (infold != "" && (infold in nc) && !(infold in done)) emit(infold)
      for (i = 1; i <= nf; i++) {
        fold = order[i]
        if (!(fold in done)) { print ""; print "## " fold; emit(fold) }
      }
      printf "ADDED=%d SKIPPED=%d\n", added, skipped > "/dev/stderr"
    }
  ' "$file" "$cands" "$file" >"$tmp" 2>"$stats" || {
    rm -f "$tmp" "$stats"
    die "gộp bookmark thất bại"
  }
  replace_store "$tmp"
  cat "$stats"
  rm -f "$stats"
}

# ---------------------------------------------------------------- đọc nguồn ngoài thành TSV
parse_md() {
  awk "$AWK_COMMON"'
    /^## / { folder = trim(substr($0, 4)); next }
    parse_entry($0) {
      if (t_url !~ /^https?:\/\//) next
      gsub(/[\t]/, " ", t_title); gsub(/[\t]/, " ", t_note)
      printf "%s\t%s\t%s\t%s\n", (folder == "" ? "Inbox" : folder), t_title, t_url, t_note
    }
  ' "$1"
}

parse_html() {
  awk "$AWK_COMMON"'
    function unesc(s) {
      gsub(/&lt;/, "<", s); gsub(/&gt;/, ">", s); gsub(/&quot;/, "\"", s); gsub(/&#39;/, "\047", s); gsub(/&amp;/, "\\&", s)
      return s
    }
    function path(   i, p) {
      p = ""
      for (i = 1; i <= depth; i++) if (stack[i] != "") p = p (p == "" ? "" : "/") stack[i]
      return p == "" ? "Inbox" : p
    }
    {
      low = tolower($0)
      if (match(low, /<h3[^>]*>/)) {
        s = RSTART + RLENGTH
        e = index(substr(low, s), "</h3>")
        if (e > 0) pending = trim(unesc(substr($0, s, e - 1)))
      }
      if (index(low, "<dl")) { depth++; stack[depth] = pending; pending = "" }
      i = index(low, "href=\"")
      if (i > 0 && index(low, "<a ") > 0) {
        rest = substr($0, i + 6)
        j = index(rest, "\"")
        url = substr(rest, 1, j - 1)
        after = substr(rest, j + 1)
        k = index(after, ">")
        title = substr(after, k + 1)
        l = index(tolower(title), "</a>")
        if (l > 0) title = substr(title, 1, l - 1)
        title = trim(unesc(title)); url = unesc(url)
        gsub(/[\t]/, " ", title)
        if (url ~ /^https?:\/\// && title != "") printf "%s\t%s\t%s\t\n", path(), title, url
      }
      if (index(low, "</dl")) { stack[depth] = ""; if (depth > 0) depth-- }
    }
  ' "$1"
}

# Đọc một nguồn (đường dẫn hoặc URL), in TSV ra stdout
load_source() {
  local src="$1" path name tmp=""
  case "$src" in
    http://* | https://*)
      tmp="$(mktemp)"
      curl -fsSL --max-time 30 "$src" -o "$tmp" || {
        rm -f "$tmp"
        die "không tải được $src"
      }
      path="$tmp"
      name="${src%%\?*}"
      ;;
    *)
      path="${src/#\~/$HOME}"
      [ -f "$path" ] || die "không thấy nguồn $src"
      name="$path"
      ;;
  esac
  case "$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]')" in
    *.html | *.htm) parse_html "$path" ;;
    *) parse_md "$path" ;;
  esac
  [ -z "$tmp" ] || rm -f "$tmp"
}

# ---------------------------------------------------------------- lệnh
cmd_add() {
  local url="" title="" folder="" note=""
  while [ $# -gt 0 ]; do
    case "$1" in
      -t)
        title="${2:?-t cần tiêu đề}"; shift 2
        ;;
      -f)
        folder="${2:?-f cần tên thư mục}"; shift 2
        ;;
      -n)
        note="${2:?-n cần ghi chú}"; shift 2
        ;;
      -*) die "add: không hiểu '$1'" ;;
      *)
        [ -z "$url" ] || die "add: chỉ nhận một URL"
        url="$1"; shift
        ;;
    esac
  done
  [ -n "$url" ] || die "add: thiếu URL (add <url> [-t tiêu đề] [-f thư mục] [-n ghi chú])"
  [[ "$url" =~ ^https?://[^[:space:]]+$ ]] || die "add: '$url' không phải URL http(s)"

  init_store
  local found
  found="$(BM_URL="$url" awk "$AWK_COMMON"'
    BEGIN { want = norm(ENVIRON["BM_URL"]) }
    /^## / { folder = trim(substr($0, 4)); next }
    parse_entry($0) && norm(t_url) == want { print folder; exit }
  ' "$file")"
  if [ -n "$found" ]; then
    echo "đã có trong thư mục '$found', bỏ qua: $url"
    return 0
  fi

  if [ -z "$title" ]; then
    title="$(fetch_title "$url")"
    [ -n "$title" ] || title="$(printf '%s' "$url" | sed 's#^[a-z]*://##; s#/.*##')"
  fi
  local cands
  cands="$(mktemp)"
  printf '%s\t%s\t%s\t%s\n' "$(clean_folder "$folder")" "$(clean_title "$title")" "$(clean_url "$url")" "$(clean_field "$note")" >"$cands"
  merge_candidates "$cands" >/dev/null
  rm -f "$cands"
  echo "đã thêm vào '$(clean_folder "$folder")': $(clean_title "$title")"
}

cmd_list() {
  local folder="" query="" mode="text"
  while [ $# -gt 0 ]; do
    case "$1" in
      -f)
        folder="${2:?-f cần tên thư mục}"; shift 2
        ;;
      -q)
        query="${2:?-q cần từ khoá}"; shift 2
        ;;
      --folders)
        mode="folders"; shift
        ;;
      --tsv)
        mode="tsv"; shift
        ;;
      *) die "list: không hiểu '$1'" ;;
    esac
  done
  need_store
  BM_F="$(printf '%s' "$folder" | tr '[:upper:]' '[:lower:]')" BM_Q="$(printf '%s' "$query" | tr '[:upper:]' '[:lower:]')" BM_MODE="$mode" \
    awk "$AWK_COMMON"'
      BEGIN { ff = ENVIRON["BM_F"]; q = ENVIRON["BM_Q"]; mode = ENVIRON["BM_MODE"] }
      /^## / {
        folder = trim(substr($0, 4))
        if (!(folder in count)) { order[++nf] = folder; count[folder] = 0 }
        next
      }
      parse_entry($0) {
        if (ff != "" && index(tolower(folder), ff) == 0) next
        if (q != "" && index(tolower(t_title " " t_url " " t_note), q) == 0) next
        count[folder]++; total++
        if (mode == "tsv") { printf "%s\t%s\t%s\n", folder, t_title, t_url; next }
        if (mode == "folders") next
        if (folder != shown) { print "## " folder; shown = folder }
        printf "  %s  %s%s\n", t_title, t_url, (t_note != "" ? "  — " t_note : "")
      }
      END {
        if (mode == "folders") {
          for (i = 1; i <= nf; i++) if (ff == "" || index(tolower(order[i]), ff) > 0) printf "%s (%d)\n", order[i], count[order[i]]
        } else if (mode == "text") printf "\n%d bookmark\n", total
      }
    ' "$file"
}

cmd_export() {
  local out=""
  while [ $# -gt 0 ]; do
    case "$1" in
      -o)
        out="${2:?-o cần tên file}"; shift 2
        ;;
      *) die "export: không hiểu '$1'" ;;
    esac
  done
  need_store
  local html
  html="$(mktemp)"
  awk "$AWK_COMMON"'
    function esc(s) { gsub(/&/, "\\&amp;", s); gsub(/</, "\\&lt;", s); gsub(/>/, "\\&gt;", s); gsub(/"/, "\\&quot;", s); return s }
    /^## / {
      folder = trim(substr($0, 4))
      if (!(folder in ne)) { fl[++nf] = folder; ne[folder] = 0 }
      next
    }
    parse_entry($0) {
      if (folder == "") next
      ne[folder]++
      et[folder, ne[folder]] = t_title; eu[folder, ne[folder]] = t_url; en[folder, ne[folder]] = t_note
    }
    END {
      # sắp theo từng cấp thư mục: đổi "/" thành ký tự nhỏ nhất để "A" và "A/B" đứng liền nhau
      for (i = 1; i <= nf; i++) { key[i] = fl[i]; gsub(/\//, "\001", key[i]) }
      for (i = 2; i <= nf; i++) {
        v = key[i]; j = i - 1
        while (j >= 1 && key[j] > v) { key[j + 1] = key[j]; j-- }
        key[j + 1] = v
      }
      print "<!DOCTYPE NETSCAPE-Bookmark-file-1>"
      print "<!-- Tạo bởi scripts/bookmarks.sh; sửa bookmarks.md rồi export lại, đừng sửa file này -->"
      print "<META HTTP-EQUIV=\"Content-Type\" CONTENT=\"text/html; charset=UTF-8\">"
      print "<TITLE>Bookmarks</TITLE>"
      print "<H1>Bookmarks</H1>"
      print "<DL><p>"
      depth = 0
      for (i = 1; i <= nf; i++) {
        name = key[i]; gsub(/\001/, "/", name)
        n = split(name, p, "/")
        c = 0
        while (c < depth && c < n && stack[c + 1] == p[c + 1]) c++
        while (depth > c) { print pad(depth) "</DL><p>"; depth-- }
        for (k = c + 1; k <= n; k++) {
          depth++; stack[depth] = p[k]
          print pad(depth) "<DT><H3>" esc(p[k]) "</H3>"
          print pad(depth) "<DL><p>"
        }
        for (e = 1; e <= ne[name]; e++) {
          print pad(depth + 1) "<DT><A HREF=\"" esc(eu[name, e]) "\">" esc(et[name, e]) "</A>"
          if (en[name, e] != "") print pad(depth + 1) "<DD>" esc(en[name, e])
        }
      }
      while (depth > 0) { print pad(depth) "</DL><p>"; depth-- }
      print "</DL><p>"
    }
  ' "$file" >"$html"
  if [ -n "$out" ]; then
    mv "$html" "$out"
    echo "đã xuất ra $out"
  else
    cat "$html"
    rm -f "$html"
  fi
}

cmd_sync() {
  local srcs=() line cands
  if [ $# -gt 0 ]; then
    srcs=("$@")
  else
    [ -f "$sources_file" ] || die "không có nguồn nào: truyền đường dẫn / URL, hoặc tạo $sources_file (mỗi dòng một nguồn)"
    while IFS= read -r line || [ -n "$line" ]; do
      line="$(printf '%s' "$line" | sed 's/^[ \t]*//; s/[ \t\r]*$//')"
      case "$line" in '' | '#'*) continue ;; esac
      srcs[${#srcs[@]}]="$line"
    done <"$sources_file"
    [ ${#srcs[@]} -gt 0 ] || die "$sources_file không có nguồn nào"
  fi
  init_store
  cands="$(mktemp)"
  local s
  for s in "${srcs[@]}"; do
    load_source "$s" >>"$cands"
  done
  if [ ! -s "$cands" ]; then
    rm -f "$cands"
    echo "các nguồn không có bookmark http(s) nào"
    return 0
  fi
  local result
  result="$(merge_candidates "$cands")"
  rm -f "$cands"
  echo "sync ${#srcs[@]} nguồn: $(printf '%s' "$result" | sed 's/ADDED=\([0-9]*\) SKIPPED=\([0-9]*\)/thêm \1 mới, bỏ qua \2 trùng/')"
}

cmd_dedupe() {
  local dry=0
  while [ $# -gt 0 ]; do
    case "$1" in
      --dry-run)
        dry=1; shift
        ;;
      *) die "dedupe: không hiểu '$1'" ;;
    esac
  done
  need_store
  local tmp
  tmp="$(mktemp "$file.XXXXXX")"
  awk "$AWK_COMMON"'
    /^## / { folder = trim(substr($0, 4)); print; next }
    parse_entry($0) {
      key = norm(t_url)
      if (key in first) {
        removed++
        printf "trùng: %s (giữ ở \"%s\", bỏ ở \"%s\")\n", t_url, first[key], folder > "/dev/stderr"
        next
      }
      first[key] = folder
    }
    { print }
    END { printf "REMOVED=%d\n", removed > "/dev/stderr" }
  ' "$file" >"$tmp" 2>"$tmp.log" || {
    rm -f "$tmp" "$tmp.log"
    die "dedupe thất bại"
  }
  local removed
  removed="$(sed -n 's/^REMOVED=//p' "$tmp.log")"
  grep -v '^REMOVED=' "$tmp.log" || true
  rm -f "$tmp.log"
  if [ "$dry" -eq 1 ] || [ "$removed" -eq 0 ]; then
    rm -f "$tmp"
    echo "$removed URL trùng$([ "$dry" -eq 1 ] && echo ' (chạy thử, chưa xoá gì)')"
    return 0
  fi
  replace_store "$tmp"
  echo "đã bỏ $removed URL trùng (bản cũ ở $file.bak)"
}

# ---------------------------------------------------------------- vào việc
cmd="${1:-}"
[ $# -eq 0 ] || shift
case "$cmd" in
  add) cmd_add "$@" ;;
  list) cmd_list "$@" ;;
  export) cmd_export "$@" ;;
  sync) cmd_sync "$@" ;;
  dedupe) cmd_dedupe "$@" ;;
  path) echo "$file" ;;
  "" | -h | --help | help) usage ;;
  *)
    echo "lỗi: không hiểu lệnh '$cmd'" >&2
    usage >&2
    exit 2
    ;;
esac
