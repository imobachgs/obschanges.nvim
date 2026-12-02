local ts = require('obschanges.timestamp')

local function utc(y, mo, d, h, mi, s)
  -- os.time interprets the table in local time; derive the UTC epoch without relying on the TZ.
  local function days_from_civil(yy, mm, dd)
    yy = mm <= 2 and yy - 1 or yy
    local era = math.floor(yy / 400)
    local yoe = yy - era * 400
    local doy = math.floor((153 * (mm + (mm > 2 and -3 or 9)) + 2) / 5) + dd - 1
    local doe = yoe * 365 + math.floor(yoe / 4) - math.floor(yoe / 100) + doy
    return era * 146097 + doe - 719468
  end
  return days_from_civil(y, mo, d) * 86400 + h * 3600 + mi * 60 + s
end

local ENTRY = {
  '-------------------------------------------------------------------',
  'Tue Dec  1 10:00:00 UTC 2026 - John Roe <john@example.com>',
  '',
  '- Initial version',
  '',
}

local function open(lines)
  vim.cmd('enew!')
  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
  vim.bo.filetype = 'obschanges'
  return vim.api.nvim_get_current_buf()
end

local function with_clock(epoch, fn)
  local orig = ts.now
  ts.now = function() return epoch end
  local ok, err = pcall(fn)
  ts.now = orig
  if not ok then error(err, 0) end
end

describe('datetime format', function()
  it('matches the test vectors', function()
    eq('Wed Dec  2 07:06:28 UTC 2026', ts.format(utc(2026, 12, 2, 7, 6, 28)))
    eq('Tue Dec 15 07:06:28 UTC 2026', ts.format(utc(2026, 12, 15, 7, 6, 28)))
    eq('Tue Jan  5 07:06:28 UTC 2027', ts.format(utc(2027, 1, 5, 7, 6, 28)))
  end)

  it('does not depend on the locale or timezone', function()
    local old = os.setlocale(nil, 'time')
    os.setlocale('de_DE.UTF-8', 'time')
    os.setlocale('es_ES.UTF-8', 'time')
    eq('Wed Dec  2 07:06:28 UTC 2026', ts.format(utc(2026, 12, 2, 7, 6, 28)))
    os.setlocale(old, 'time')
  end)
end)

describe(':ObschangesNow', function()
  it('updates only the datetime of the entry header', function()
    requires_parser()
    local buf = open(ENTRY)
    vim.api.nvim_win_set_cursor(0, { 4, 3 })
    with_clock(utc(2026, 12, 2, 7, 6, 28), function() vim.cmd('ObschangesNow') end)
    local expected = vim.deepcopy(ENTRY)
    expected[2] = 'Wed Dec  2 07:06:28 UTC 2026 - John Roe <john@example.com>'
    eq(expected, vim.api.nvim_buf_get_lines(buf, 0, -1, false))
  end)

  it('changes only the entry at the cursor', function()
    requires_parser()
    local second = {
      '-------------------------------------------------------------------',
      'Mon Nov 30 09:00:00 UTC 2026 - Jane Doe <jane@example.com>',
      '',
      '- Older',
      '',
    }
    local lines = vim.list_extend(vim.deepcopy(ENTRY), second)
    local buf = open(lines)
    vim.api.nvim_win_set_cursor(0, { 9, 0 })
    with_clock(utc(2026, 12, 2, 7, 6, 28), function() vim.cmd('ObschangesNow') end)
    local expected = vim.deepcopy(lines)
    expected[7] = 'Wed Dec  2 07:06:28 UTC 2026 - Jane Doe <jane@example.com>'
    eq(expected, vim.api.nvim_buf_get_lines(buf, 0, -1, false))
  end)

  it('keeps the cursor relative to the surrounding text', function()
    requires_parser()
    open({ ENTRY[1], 'Tue Dec 1 10:00:00 UTC 2026 - John Roe <john@example.com>', '', '- x', '' })
    -- the old datetime is one character shorter than the new one
    vim.api.nvim_win_set_cursor(0, { 2, 35 })
    local before = vim.api.nvim_get_current_line():sub(36, 39)
    with_clock(utc(2026, 12, 2, 7, 6, 28), function() vim.cmd('ObschangesNow') end)
    local col = vim.api.nvim_win_get_cursor(0)[2]
    eq(before, vim.api.nvim_get_current_line():sub(col + 1, col + 4))
  end)

  it('reports an error outside an entry and leaves the buffer unchanged', function()
    requires_parser()
    local lines = { 'preamble', '', unpack(ENTRY) }
    local buf = open(lines)
    local messages = {}
    local orig = vim.notify
    vim.notify = function(msg) messages[#messages + 1] = msg end
    vim.api.nvim_win_set_cursor(0, { 1, 0 })
    vim.cmd('ObschangesNow')
    vim.notify = orig
    eq(lines, vim.api.nvim_buf_get_lines(buf, 0, -1, false))
    eq(1, #messages)
  end)

  it('is a single undoable edit', function()
    requires_parser()
    local buf = open(ENTRY)
    vim.o.undolevels = vim.o.undolevels -- start a new undo block after the setup
    vim.api.nvim_win_set_cursor(0, { 4, 0 })
    with_clock(utc(2026, 12, 2, 7, 6, 28), function() vim.cmd('ObschangesNow') end)
    vim.cmd('undo')
    eq(ENTRY, vim.api.nvim_buf_get_lines(buf, 0, -1, false))
  end)

  it('has no default key mapping', function()
    for _, mode in ipairs({ 'n', 'i', 'v', 'x', 'o' }) do
      for _, map in ipairs(vim.api.nvim_get_keymap(mode)) do
        local text = (map.rhs or '') .. ' ' .. (map.desc or '')
        if map.lhs ~= '<Plug>(obschanges-now)' then
          eq(false, text:find('ObschangesNow', 1, true) ~= nil or text:find('obschanges-now', 1, true) ~= nil, map.lhs)
        end
      end
    end
    eq(2, vim.fn.exists(':ObschangesNow'))
  end)
end)
