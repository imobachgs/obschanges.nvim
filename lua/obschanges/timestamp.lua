local M = {}

local DAYS = { 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat' }
local MONTHS = { 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec' }

--- Current time as seconds since the epoch. A separate function so tests can replace it.
---@return integer
function M.now()
  return os.time()
end

--- Datetime text for an instant, in UTC and independent of locale and timezone.
--- For example: `Wed Dec  2 07:06:28 UTC 2026`.
---@param epoch integer
---@return string
function M.format(epoch)
  local t = os.date('!*t', epoch) --[[@as osdateparam]]
  return ('%s %s %2d %02d:%02d:%02d UTC %d'):format(
    DAYS[t.wday], MONTHS[t.month], t.day, t.hour, t.min, t.sec, t.year
  )
end

---@param node TSNode
---@param type string
---@return TSNode?
local function find_descendant(node, type)
  for child in node:iter_children() do
    if child:type() == type then
      return child
    end
    local found = find_descendant(child, type)
    if found then
      return found
    end
  end
end

--- The `datetime` node of the entry that contains the position, or nil.
---@param buf integer
---@param pos {[1]: integer, [2]: integer} (row, col), 0-based
---@return TSNode?
function M.datetime_at(buf, pos)
  local ok, parser = pcall(vim.treesitter.get_parser, buf, 'obschanges')
  if not ok or not parser then
    return nil
  end
  parser:parse()
  local node = vim.treesitter.get_node({ bufnr = buf, pos = pos })
  while node and node:type() ~= 'change' do
    node = node:parent()
  end
  return node and find_descendant(node, 'datetime') or nil
end

--- Set the datetime of the entry at the cursor to the current time.
function M.update()
  local buf = vim.api.nvim_get_current_buf()
  local cursor = vim.api.nvim_win_get_cursor(0)
  local row, col = cursor[1] - 1, cursor[2]
  local node = M.datetime_at(buf, { row, col })
  if not node then
    vim.notify('obschanges: the cursor is not in a change entry with a datetime', vim.log.levels.WARN)
    return
  end
  local sr, sc, er, ec = node:range()
  local new = M.format(M.now())
  vim.api.nvim_buf_set_text(buf, sr, sc, er, ec, { new })
  -- Keep the cursor where it was relative to the text around the datetime.
  if row == sr then
    local delta = #new - (ec - sc)
    if col >= ec then
      col = col + delta
    else
      col = math.min(col, sc + #new)
    end
    vim.api.nvim_win_set_cursor(0, { row + 1, col })
  end
end

return M
