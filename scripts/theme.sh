#!/bin/bash
# Đổi theme của iTerm và Neovim cùng lúc, cùng sáng hoặc cùng tối, bằng một lệnh.
#
#   scripts/theme.sh                         xem theme và chế độ đang dùng
#   scripts/theme.sh list                    liệt kê theme có sẵn (ở terminal thì kèm màu xem trước)
#   scripts/theme.sh <theme> [auto|light|dark]   đổi theme; bỏ chế độ thì giữ chế độ hiện tại
#   scripts/theme.sh auto|light|dark         giữ theme, đổi chế độ
#   scripts/theme.sh apply                   áp lại trạng thái hiện tại lên iTerm (sau khi cập nhật repo hoặc cài iTerm)
#
# Chế độ: auto theo hệ thống (iTerm tự sáng / tối theo macOS, Neovim theo màu nền terminal); light hoặc dark là
# cố định, bất kể hệ thống. Chưa chọn gì thì là rose-pine auto, đúng như trước khi có lệnh này.
#
# Trạng thái là một dòng "<theme> <chế độ>" ở $THEME_STATE, mặc định ${XDG_STATE_HOME:-~/.local/state}/dot/theme.
# Neovim đọc file đó lúc khởi động và tự nạp lại khi nó đổi (config/nvim/lua/configs/theme.lua).
# iTerm (chỉ macOS): ghi profile động "dot-theme" vào $THEME_ITERM_DIR, mặc định thư mục DynamicProfiles của iTerm,
# kế thừa profile "Default" (font, phím giữ nguyên) và chỉ thay bảng màu; iTerm nạp lại ngay nên cửa sổ đang dùng
# profile này đổi màu tức thì. Phiên còn ở profile "Default" thì được đẩy thẳng bảng màu bằng mã escape (đổi ngay
# nhưng chỉ tạm). Muốn bền và cửa sổ mới cũng dùng thì đặt dot-theme làm profile mặc định một lần: Settings >
# Profiles > dot-theme > Other Actions > Set as Default.
# THEME_NO_ITERM=1 bỏ qua iTerm; THEME_TTY=<tty> chỉ đẩy màu vào đúng phiên đó (để thử).

set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
palettes="$here/theme-palettes.tsv"
state_file="${THEME_STATE:-${XDG_STATE_HOME:-$HOME/.local/state}/dot/theme}"
iterm_dir="${THEME_ITERM_DIR:-$HOME/Library/Application Support/iTerm2/DynamicProfiles}"
profile_name="dot-theme"
profile_guid="5E1B0C3A-D07A-4E5C-9A7B-2C0DE7E3A001"
default_theme="rose-pine"
default_mode="auto"

die() {
  echo "lỗi: $*" >&2
  exit 1
}

usage() {
  sed -n '2,20p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

[ -r "$palettes" ] || die "không thấy bảng màu $palettes"

theme_names() {
  awk '!/^#/ && NF { if (!seen[$1]++) print $1 }' "$palettes"
}

is_theme() {
  theme_names | grep -x -- "$1" >/dev/null
}

is_mode() {
  case "$1" in auto | light | dark) return 0 ;; *) return 1 ;; esac
}

# Đọc trạng thái vào cur_theme / cur_mode; file thiếu hoặc hỏng thì dùng mặc định
load_state() {
  local t="" m=""
  cur_theme=$default_theme
  cur_mode=$default_mode
  if [ -r "$state_file" ]; then
    read -r t m <"$state_file" || true
    if is_theme "$t" && is_mode "$m"; then
      cur_theme=$t
      cur_mode=$m
    fi
  fi
}

# Ghi qua file tạm rồi mv để Neovim không bao giờ đọc phải file dở dang
write_state() {
  local tmp
  mkdir -p "$(dirname "$state_file")"
  tmp="$state_file.tmp.$$"
  printf '%s %s\n' "$1" "$2" >"$tmp"
  mv "$tmp" "$state_file"
}

# In plist XML của profile động cho theme $1 ở chế độ $2.
# auto: bật "tách màu sáng / tối", khoá (Light) lấy từ dòng light, khoá (Dark) từ dòng dark.
# light hoặc dark: tắt tách màu, cả ba bộ khoá cùng lấy từ dòng đó nên hệ thống đổi sáng / tối cũng không ảnh hưởng.
# Badge, Cursor Guide và Tab để nguyên theo profile cha (có độ trong suốt riêng, mặc định không bật).
render_profile() {
  awk -v theme="$1" -v mode="$2" -v pname="$profile_name" -v guid="$profile_guid" '
    function hex2(s,   i, n) {
      n = 0
      for (i = 1; i <= 2; i++) n = n * 16 + index("0123456789abcdef", substr(s, i, 1)) - 1
      return n
    }
    function color(key, h) {
      h = tolower(h)
      printf "    <key>%s</key>\n", key
      printf "    <dict><key>Alpha Component</key><real>1</real><key>Blue Component</key><real>%.6f</real>", hex2(substr(h, 6, 2)) / 255
      printf "<key>Color Space</key><string>sRGB</string><key>Green Component</key><real>%.6f</real>", hex2(substr(h, 4, 2)) / 255
      printf "<key>Red Component</key><real>%.6f</real></dict>\n", hex2(substr(h, 2, 2)) / 255
    }
    function emit(suffix, row,   i, f) {
      split(row, f, " ")
      color("Background Color" suffix, f[3])
      color("Foreground Color" suffix, f[4])
      color("Bold Color" suffix, f[5])
      color("Cursor Color" suffix, f[6])
      color("Cursor Text Color" suffix, f[7])
      color("Selection Color" suffix, f[8])
      color("Selected Text Color" suffix, f[9])
      color("Link Color" suffix, f[14])
      color("Match Background Color" suffix, f[13])
      for (i = 0; i <= 15; i++) color("Ansi " i " Color" suffix, f[10 + i])
    }
    !/^#/ && NF { rows[$1 " " $2] = $0 }
    END {
      if (mode == "auto") { dark = rows[theme " dark"]; light = rows[theme " light"] }
      else { dark = rows[theme " " mode]; light = dark }
      if (dark == "" || light == "") exit 3
      print "<?xml version=\"1.0\" encoding=\"UTF-8\"?>"
      print "<plist version=\"1.0\">"
      print "<dict>"
      print "  <key>Profiles</key>"
      print "  <array>"
      print "    <dict>"
      printf "    <key>Name</key><string>%s</string>\n", pname
      printf "    <key>Guid</key><string>%s</string>\n", guid
      print "    <key>Dynamic Profile Parent Name</key><string>Default</string>"
      printf "    <key>Use Separate Colors for Light and Dark Mode</key>%s\n", (mode == "auto" ? "<true/>" : "<false/>")
      emit("", dark)
      emit(" (Light)", light)
      emit(" (Dark)", dark)
      print "    </dict>"
      print "  </array>"
      print "</dict>"
      print "</plist>"
    }
  ' "$palettes"
}

has_iterm() {
  [ -z "${THEME_NO_ITERM:-}" ] && [ "$(uname)" = Darwin ] && { [ -d "$iterm_dir" ] || [ -d /Applications/iTerm.app ]; }
}

# Ghi profile động nếu nội dung đổi. Kiểm plist trước khi đặt vào thư mục iTerm theo dõi: một file hỏng
# làm iTerm bỏ qua cả thư mục và hiện cảnh báo.
install_profile() {
  local tmp target
  target="$iterm_dir/$profile_name.plist"
  mkdir -p "$iterm_dir"
  tmp="$(dirname "$iterm_dir")/.$profile_name.tmp.$$"
  render_profile "$1" "$2" >"$tmp" || {
    rm -f "$tmp"
    die "không dựng được profile cho $1 ($2)"
  }
  if command -v plutil >/dev/null 2>&1 && ! plutil -lint "$tmp" >/dev/null 2>&1; then
    rm -f "$tmp"
    die "profile iTerm dựng ra không hợp lệ, không ghi"
  fi
  if [ -f "$target" ] && cmp -s "$tmp" "$target"; then
    rm -f "$tmp"
    return 0
  fi
  mv "$tmp" "$target"
}

# Mỗi dòng: "<tty>|<tên profile>" của mọi phiên iTerm đang mở
iterm_sessions() {
  osascript 2>/dev/null <<'OSA' || true
tell application "iTerm2"
  set out to ""
  repeat with i from 1 to (count of windows)
    try
      repeat with t in tabs of (window i)
        repeat with s in sessions of t
          try
            set out to out & (tty of s) & "|" & (profile name of s) & linefeed
          end try
        end repeat
      end repeat
    end try
  end repeat
  return out
end tell
OSA
}

# Các dòng mã escape SetColors của iTerm cho bảng màu của theme $1 ở chế độ $2 (light hoặc dark)
render_colors() {
  awk -v theme="$1" -v mode="$2" '
    function put(key, hex) { printf "\033]1337;SetColors=%s=srgb:%s\007", key, substr(hex, 2) }
    !/^#/ && NF && $1 == theme && $2 == mode { found = 1; split($0, f, " ") }
    END {
      if (!found) exit 3
      put("bg", f[3]); put("fg", f[4]); put("bold", f[5]); put("curbg", f[6]); put("curfg", f[7])
      put("selbg", f[8]); put("selfg", f[9]); put("link", f[14]); put("match", f[13])
      split("black red green yellow blue magenta cyan white br_black br_red br_green br_yellow br_blue br_magenta br_cyan br_white", names, " ")
      for (i = 1; i <= 16; i++) put(names[i], f[9 + i])
    }
  ' "$palettes"
}

# auto thì hỏi hệ thống đang sáng hay tối (macOS không có khoá AppleInterfaceStyle khi đang sáng)
effective_mode() {
  if [ "$1" != auto ]; then
    echo "$1"
  elif [ "$(defaults read -g AppleInterfaceStyle 2>/dev/null || true)" = Dark ]; then
    echo dark
  else
    echo light
  fi
}

# Phiên còn ở profile Default thì profile dot-theme không tới được (mã escape SetProfile của iTerm 3.7 bị bỏ qua
# khi thử), nên đẩy thẳng bảng màu vào phiên bằng SetColors qua tty của nó. Đổi ngay nhưng chỉ tạm: iTerm nạp lại
# màu của profile khi hệ thống đổi sáng / tối. Phiên đang dùng dot-theme không cần đẩy, chúng đổi theo file profile.
push_colors() {
  local eff tty prof n=0
  pgrep -x iTerm2 >/dev/null 2>&1 || return 0
  eff="$(effective_mode "$2")"
  while IFS='|' read -r tty prof; do
    [ "$prof" = Default ] || continue
    [ -z "${THEME_TTY:-}" ] || [ "$tty" = "$THEME_TTY" ] || continue
    if { render_colors "$1" "$eff" >"$tty"; } 2>/dev/null; then
      n=$((n + 1))
    fi
  done <<EOF
$(iterm_sessions)
EOF
  if [ "$n" -gt 0 ]; then
    echo "iTerm: $n phiên đang ở profile Default đổi màu tạm; muốn bền thì đặt $profile_name làm profile mặc định"
  fi
}

apply_iterm() {
  if ! has_iterm; then
    echo "iTerm: bỏ qua (không phải macOS, chưa cài iTerm, hoặc THEME_NO_ITERM=1)"
    return 0
  fi
  install_profile "$1" "$2"
  push_colors "$1" "$2"
  echo "iTerm: profile $profile_name đã cập nhật, cửa sổ đang dùng nó đổi màu ngay"
}

describe_mode() {
  case "$1" in
    auto) echo "auto (theo hệ thống)" ;;
    *) echo "$1 (cố định)" ;;
  esac
}

cmd_status() {
  local guid=""
  load_state
  echo "Theme:   $cur_theme"
  echo "Chế độ:  $(describe_mode "$cur_mode")"
  echo "Trạng thái: $state_file"
  if has_iterm; then
    if [ -f "$iterm_dir/$profile_name.plist" ]; then
      guid="$(defaults read com.googlecode.iterm2 "Default Bookmark Guid" 2>/dev/null || true)"
      if [ "$guid" = "$profile_guid" ]; then
        echo "iTerm:   profile $profile_name đang là profile mặc định"
      else
        echo "iTerm:   profile $profile_name đã có; chưa là mặc định nên cửa sổ mới còn dùng Default"
        echo "         (Settings > Profiles > $profile_name > Other Actions > Set as Default)"
      fi
    else
      echo "iTerm:   chưa có profile $profile_name, chạy: scripts/theme.sh apply"
    fi
  fi
}

cmd_list() {
  if [ -t 1 ]; then
    awk '
      function hex2(s,   i, n) {
        n = 0
        for (i = 1; i <= 2; i++) n = n * 16 + index("0123456789abcdef", substr(s, i, 1)) - 1
        return n
      }
      function bg(h) { h = tolower(h); return sprintf("\033[48;2;%d;%d;%dm", hex2(substr(h, 2, 2)), hex2(substr(h, 4, 2)), hex2(substr(h, 6, 2))) }
      function strip(f,   s, i) {
        s = bg(f[3]) "  "
        for (i = 1; i <= 6; i++) s = s bg(f[10 + i]) "  "
        return s "\033[0m"
      }
      !/^#/ && NF {
        split($0, f, " ")
        if (!(f[1] in order)) { order[f[1]] = ++n; names[n] = f[1] }
        line[f[1] " " f[2]] = strip(f)
      }
      END { for (i = 1; i <= n; i++) printf "%-11s dark %s   light %s\n", names[i], line[names[i] " dark"], line[names[i] " light"] }
    ' "$palettes"
  else
    theme_names
  fi
}

cmd_set() {
  local theme="$1" mode="$2"
  write_state "$theme" "$mode"
  echo "Theme: $theme, chế độ $(describe_mode "$mode")"
  apply_iterm "$theme" "$mode"
  echo "Neovim: đọc $state_file; cửa sổ đang mở tự đổi trong giây lát, cửa sổ mới dùng luôn"
}

cmd_apply() {
  load_state
  apply_iterm "$cur_theme" "$cur_mode"
}

case "${1:-}" in
  "") cmd_status ;;
  -h | --help | help) usage ;;
  list) cmd_list ;;
  apply) cmd_apply ;;
  auto | light | dark)
    [ $# -eq 1 ] || die "sau chế độ không cần thêm gì; muốn đổi cả theme thì viết: theme.sh <theme> $1"
    load_state
    cmd_set "$cur_theme" "$1"
    ;;
  *)
    is_theme "$1" || die "không có theme '$1'. Các theme có sẵn: $(theme_names | tr '\n' ' ')"
    [ $# -le 2 ] || die "quá nhiều đối số"
    if [ $# -eq 2 ]; then
      is_mode "$2" || die "chế độ phải là auto, light hoặc dark (nhận được '$2')"
      cmd_set "$1" "$2"
    else
      load_state
      cmd_set "$1" "$cur_mode"
    fi
    ;;
esac
