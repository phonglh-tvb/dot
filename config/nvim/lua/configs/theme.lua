-- Theme của Neovim, đi cùng scripts/theme.sh (một lệnh đổi cả iTerm lẫn Neovim).
--
-- Trạng thái là một dòng "<theme> <chế độ>" ở $THEME_STATE, mặc định ${XDG_STATE_HOME:-~/.local/state}/dot/theme,
-- do scripts/theme.sh ghi. Chưa có file hoặc file hỏng thì là rose-pine auto, đúng như trước khi có lệnh đó.
--   auto:         theo 'background', mà Neovim tự đặt theo màu nền của terminal (terminal sáng thì sáng, tối thì tối)
--   light / dark: cố định, đặt thẳng 'background' (Neovim không dò lại terminal nữa)
-- Tên theme phải khớp cột đầu của scripts/theme-palettes.tsv. Neovim đang mở thì tự nạp lại khi file đổi.
-- Đổi tay vẫn được (:set background=..., Space th); lần scripts/theme.sh chạy tiếp theo thì trạng thái thắng.
local state_file = vim.env.THEME_STATE
  or ((vim.env.XDG_STATE_HOME or (vim.env.HOME .. "/.local/state")) .. "/dot/theme")

-- Everforest bản sáng mặc định khó đọc: chữ #5c6a72 chỉ 5,2:1 trên nền #fdf6e3, comment 2,6:1, màu cú pháp 2 đến 3:1.
-- Chữ gần đen, xám đọc được, các màu giữ sắc độ nhưng hạ độ sáng tới 4,5:1. Phải trùng với hàng everforest light của
-- scripts/theme-palettes.tsv (c1 đến c6 là red, green, yellow, blue, purple, aqua) để editor và terminal cùng màu.
-- Mỗi màu là { hex, mã xterm-256 }, đúng kiểu plugin đòi.
-- stylua: ignore
local everforest_light = {
  fg     = { "#232a2e", "235" },
  grey0  = { "#85937d", "102" }, -- số dòng
  grey1  = { "#677465", "242" }, -- comment
  grey2  = { "#566155", "240" },
  red    = { "#e20d09", "160" },
  orange = { "#b95309", "130" },
  yellow = { "#926900", "94" },
  green  = { "#697801", "64" },
  aqua   = { "#287e5e", "29" },
  blue   = { "#2f78a0", "31" },
  purple = { "#c92b97", "162" },
}

-- setup chỉ chạy một lần cho mỗi theme; theme không có setup thì dùng mặc định của plugin (đã theo 'background')
local themes = {
  ["rose-pine"] = {
    setup = function()
      require("rose-pine").setup { variant = "auto", dark_variant = "main" }
    end,
  },
  catppuccin = {
    setup = function()
      require("catppuccin").setup { background = { light = "latte", dark = "mocha" } }
    end,
  },
  tokyonight = {
    setup = function()
      require("tokyonight").setup { style = "night", light_style = "day" }
    end,
  },
  gruvbox = {},
  everforest = {
    setup = function()
      vim.g.everforest_background = "medium"
      -- ColorSchemePre chạy cả lúc Neovim tự nạp lại theme khi 'background' đổi (auto dò ra terminal sáng), nên bản sáng
      -- luôn nhận bảng override còn bản tối thì không
      local group = vim.api.nvim_create_augroup("theme-everforest", { clear = true })
      vim.api.nvim_create_autocmd("ColorSchemePre", {
        group = group,
        pattern = "everforest",
        callback = function()
          vim.g.everforest_colors_override = vim.o.background == "light" and everforest_light or nil
        end,
      })
      -- Số dòng dùng màu nền bg5 (1,7:1) chứ không dùng bảng xám, mà bg5 còn làm nền ở nơi khác nên không override được
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = group,
        pattern = "everforest",
        callback = function()
          if vim.o.background == "light" then
            local hl = vim.api.nvim_get_hl(0, { name = "LineNr", link = false })
            vim.api.nvim_set_hl(0, "LineNr", vim.tbl_extend("force", hl, { fg = everforest_light.grey0[1] }))
          end
        end,
      })
    end,
  },
  kanagawa = {}, -- mặc định đã là wave (tối) và lotus (sáng)
}

local function read_state()
  local f = io.open(state_file)
  local line = f and f:read "*l" or ""
  if f then
    f:close()
  end
  local name, mode = line:match "^(%S+)%s+(%S+)$"
  if name and themes[name] and (mode == "auto" or mode == "light" or mode == "dark") then
    return name, mode
  end
  return "rose-pine", "auto"
end

-- Nền hiện tại của hệ thống, dùng khi từ chế độ cố định trở về auto lúc Neovim đang chạy: 'background' đã bị
-- đặt tay nên Neovim không dò lại terminal. Chỉ biết cách hỏi trên macOS; nơi khác thì giữ nguyên.
local function system_background()
  if vim.fn.has "mac" == 0 then
    return nil
  end
  local out = vim.system({ "defaults", "read", "-g", "AppleInterfaceStyle" }, { text = true }):wait()
  return (out.stdout or ""):match "Dark" and "dark" or "light"
end

local applied
local function apply()
  local name, mode = read_state()
  if applied == name .. " " .. mode then
    return
  end
  local was_fixed = applied and not applied:match "auto$"
  applied = name .. " " .. mode

  local theme = themes[name]
  if theme.setup then
    theme.setup()
    theme.setup = nil
  end
  if mode ~= "auto" then
    vim.o.background = mode
  elseif was_fixed then
    vim.o.background = system_background() or vim.o.background
  end
  vim.cmd.colorscheme(name)
end

apply()

-- scripts/theme.sh ghi bằng mv nên tên file đổi chỗ chứ không phải nội dung đổi: theo dõi cả thư mục.
-- Gộp các sự kiện dồn dập thành một lần nạp lại.
vim.fn.mkdir(vim.fs.dirname(state_file), "p")
local watcher, timer = vim.uv.new_fs_event(), vim.uv.new_timer()
if watcher and timer then
  watcher:start(
    vim.fs.dirname(state_file),
    {},
    vim.schedule_wrap(function(err, filename)
      if err or (filename and filename ~= vim.fs.basename(state_file)) then
        return
      end
      timer:stop()
      timer:start(
        50,
        0,
        vim.schedule_wrap(function()
          local ok, e = pcall(apply)
          if not ok then
            vim.notify("theme: " .. tostring(e), vim.log.levels.WARN)
          end
        end)
      )
    end)
  )
  -- Không giữ Neovim lại khi thoát
  watcher:unref()
  timer:unref()
end
