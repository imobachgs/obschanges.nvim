local M = {}

---@param node TSNode
---@param type string
---@return TSNode?
function M.find(node, type)
  for child in node:iter_children() do
    if child:type() == type then
      return child
    end
    local found = M.find(child, type)
    if found then
      return found
    end
  end
end

--- The `change` nodes of the buffer, in file order.
---@param buf integer
---@return TSNode[]
function M.nodes(buf)
  local ok, parser = pcall(vim.treesitter.get_parser, buf, 'obschanges')
  if not ok or not parser then
    return {}
  end
  local root = parser:parse()[1]:root()
  local nodes = {}
  for child in root:iter_children() do
    if child:type() == 'change' then
      nodes[#nodes + 1] = child
    end
  end
  return nodes
end

--- Entries of the buffer in file order, each labelled `<datetime> — <author name>`.
---@param buf? integer
---@return {label: string, lnum: integer}[] lnum is 1-based
function M.list(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  local entries = {}
  for _, node in ipairs(M.nodes(buf)) do
    local datetime = M.find(node, 'datetime')
    local name = M.find(node, 'name')
    local parts = {}
    if datetime then parts[#parts + 1] = vim.treesitter.get_node_text(datetime, buf) end
    if name then parts[#parts + 1] = vim.treesitter.get_node_text(name, buf) end
    entries[#entries + 1] = { label = table.concat(parts, ' — '), lnum = (node:range()) + 1 }
  end
  return entries
end

--- Fill the location list with the entries and open it.
function M.outline()
  local buf = vim.api.nvim_get_current_buf()
  local items = {}
  for _, entry in ipairs(M.list(buf)) do
    items[#items + 1] = { bufnr = buf, lnum = entry.lnum, text = entry.label }
  end
  vim.fn.setloclist(0, {}, ' ', { title = 'OBS changes entries', items = items })
  vim.cmd('lopen')
end

--- Move to the start of the count-th next (dir = 1) or previous (dir = -1) entry.
---@param dir 1|-1
---@param count? integer
function M.move(dir, count)
  local buf = vim.api.nvim_get_current_buf()
  local row = vim.api.nvim_win_get_cursor(0)[1]
  local target
  local entries = M.list(buf)
  for _ = 1, count or 1 do
    local found
    if dir > 0 then
      for _, e in ipairs(entries) do
        if e.lnum > row then found = e.lnum break end
      end
    else
      for i = #entries, 1, -1 do
        if entries[i].lnum < row then found = entries[i].lnum break end
      end
    end
    if not found then break end
    target, row = found, found
  end
  if target then
    vim.cmd("normal! m'")
    vim.api.nvim_win_set_cursor(0, { target, 0 })
  end
end

return M
