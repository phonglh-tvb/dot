# Đổi theme của iTerm và Neovim cùng lúc: `theme catppuccin dark`, `theme light`, `theme list`.
# Chỉ là vỏ gọi scripts/theme.sh của repo; `theme --help` cho cách dùng đầy đủ.
function theme --description 'Đổi theme iTerm + Neovim cùng lúc (scripts/theme.sh)'
    # ~/.config/fish là symlink vào repo: resolve file này để ra config/fish/functions rồi đi lên tới scripts/
    set -l here (path dirname (path resolve (status filename)))
    bash $here/../../../scripts/theme.sh $argv
end
