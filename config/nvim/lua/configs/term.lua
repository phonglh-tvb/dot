-- Terminal trong Neovim: mở mới (chia ngang / dọc) và bật / tắt theo id (chia ngang, chia dọc, cửa sổ nổi).
-- Phím ở lua/mappings.lua. Tắt là ẩn cửa sổ, shell và lịch sử giữ nguyên cho lần bật sau.
local M = {}

-- Tỉ lệ so với màn hình
local sizes = { sp = 0.3, vsp = 0.2 }
local float = { row = 0.3, col = 0.25, width = 0.5, height = 0.4 }

local terms = {} -- id -> buffer

local function open_win(pos, buf)
  if pos == "float" then
    vim.api.nvim_open_win(buf, true, {
      relative = "editor",
      row = math.ceil(float.row * vim.o.lines),
      col = math.ceil(float.col * vim.o.columns),
      width = math.ceil(float.width * vim.o.columns),
      height = math.ceil(float.height * vim.o.lines),
      border = "single",
    })
  else
    vim.cmd(pos)
    if pos == "sp" then
      vim.api.nvim_win_set_height(0, math.floor(vim.o.lines * sizes.sp))
    else
      vim.api.nvim_win_set_width(0, math.floor(vim.o.columns * sizes.vsp))
    end
    vim.api.nvim_win_set_buf(0, buf)
  end
  vim.wo.number = false
  vim.wo.relativenumber = false
end

local function create(pos)
  local buf = vim.api.nvim_create_buf(false, true)
  open_win(pos, buf)
  vim.bo[buf].buflisted = false
  vim.fn.jobstart(vim.o.shell, { term = true })
  vim.cmd "startinsert"
  return buf
end

local function alive(buf)
  if not (buf and vim.api.nvim_buf_is_valid(buf)) then
    return false
  end
  local job = vim.b[buf].terminal_job_id
  return job ~= nil and vim.fn.jobwait({ job }, 0)[1] == -1
end

-- opts = { pos = "sp" | "vsp" | "float" }
function M.new(opts)
  create(opts.pos)
end

-- opts = { pos = "sp" | "vsp" | "float", id = "<tên>" }: đang hiện thì ẩn, đang ẩn thì hiện lại, chưa có thì tạo
function M.toggle(opts)
  local buf = terms[opts.id]
  if not alive(buf) then
    terms[opts.id] = create(opts.pos)
    return
  end
  local win = vim.fn.bufwinid(buf)
  if win ~= -1 then
    vim.api.nvim_win_close(win, true)
  else
    open_win(opts.pos, buf)
    vim.cmd "startinsert"
  end
end

return M
