-- Statusline gốc của Neovim, một thanh chung cho cả cửa sổ (laststatus = 3):
-- chế độ | file [+] | nhánh git và thay đổi | ... | lỗi | LSP | dòng:cột %
-- Không phụ thuộc plugin giao diện; màu lấy từ các nhóm có sẵn của theme nên tự đổi theo sáng / tối.
local M = {}

local names = {
  n = "NORMAL",
  i = "INSERT",
  v = "VISUAL",
  V = "V-LINE",
  ["\22"] = "V-BLOCK",
  s = "SELECT",
  S = "S-LINE",
  ["\19"] = "S-BLOCK",
  R = "REPLACE",
  c = "COMMAND",
  r = "PROMPT",
  ["!"] = "SHELL",
  t = "TERMINAL",
}

-- Nhóm màu cho chế độ: nối vào nhóm của theme thay vì tự đặt mã màu
local groups = { n = "PmenuSel", i = "DiffAdd", v = "Visual", V = "Visual", ["\22"] = "Visual", R = "DiffDelete" }

local function mode_block()
  local mode = vim.api.nvim_get_mode().mode:sub(1, 1)
  return ("%%#%s# %s %%*"):format(groups[mode] or "DiffChange", names[mode] or mode:upper())
end

-- Nhánh và thay đổi lấy từ biến buffer của gitsigns; buffer ngoài repo thì không có
local function git_block()
  local head = vim.b.gitsigns_head
  if not head or head == "" then
    return ""
  end
  local status = vim.b.gitsigns_status
  return (" %s%s"):format(head, status and status ~= "" and (" " .. status) or "")
end

local function lsp_block()
  local clients = {}
  for _, client in ipairs(vim.lsp.get_clients { bufnr = 0 }) do
    clients[#clients + 1] = client.name
  end
  return #clients > 0 and (" " .. table.concat(clients, ",")) or ""
end

function M.render()
  local diagnostics = vim.diagnostic.status()
  return table.concat {
    mode_block(),
    " %f%m%r",
    git_block(),
    "%=",
    diagnostics ~= "" and (diagnostics .. " ") or "",
    lsp_block(),
    " %l:%c %p%% ",
  }
end

vim.o.statusline = "%!v:lua.require'configs.statusline'.render()"

return M
