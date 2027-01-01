#!/usr/bin/env bash
# Bộ chuyển công thức cho render-markdown.nvim: đọc LaTeX từ stdin, ghi chữ Unicode ra stdout.
# utftex không biết vài lệnh mà KaTeX (site) vẫn hiểu (\land, \gcd, \xrightarrow...), và công thức có
# chúng bị plugin báo ConvertersFailed. Công thức utftex hiểu thì giữ nguyên kết quả của nó; chỉ khi nó
# báo lỗi, script mới đổi các lệnh đó sang lệnh tương đương rồi gọi lại. File Markdown không bị đổi
# nên site hiển thị không khác.
# Dùng: printf '%s' 'p \land q' | scripts/utftex-md.sh
# Nối vào Neovim ở config/nvim/lua/configs/writing.lua; cách kiểm ở docs/neovim.md.
set -euo pipefail

if ! command -v utftex >/dev/null 2>&1; then
  echo "utftex-md: chưa cài utftex (brew install utftex)" >&2
  exit 127
fi

input=$(cat)

if out=$(printf '%s' "$input" | utftex 2>/dev/null) && [ -n "$out" ]; then
  printf '%s\n' "$out"
  exit 0
fi

printf '%s' "$input" | perl -0777 -pe '
  # lệnh utftex không biết -> lệnh tương đương mà cả utftex lẫn KaTeX đều hiểu
  s/\\land(?![A-Za-z])/\\wedge/g;
  s/\\lor(?![A-Za-z])/\\vee/g;
  s/\\lnot(?![A-Za-z])/\\neg/g;
  s/\\dbinom(?![A-Za-z])/\\binom/g;
  s/\\texttt(?![A-Za-z])/\\text/g;
  s/\\overset(?![A-Za-z])/\\stackrel/g;
  s/\\bmod(?![A-Za-z])/\\mathrm{mod}/g;
  s/\\(gcd|dim|Pr)(?![A-Za-z])/\\operatorname{$1}/g;
  # \xrightarrow{nhãn} -> \stackrel{nhãn}{\to}; nhãn có thể chứa ngoặc nhọn lồng nhau
  s/\\xrightarrow\s*(\{(?:[^{}]++|(?1))*\})/\\stackrel$1\{\\to\}/g;
  # "[" ngay sau \, \; \: \! bị utftex hiểu là đối số tuỳ chọn của lệnh đó: chèn một dấu cách
  s/(\\[,;:!])\s*\[/$1 [/g;
  # xuống dòng giữa công thức làm utftex báo lỗi; trong LaTeX nó chỉ là khoảng trắng
  s/\s*\n\s*/ /g;
' | utftex
