local LINES = {
  '-------------------------------------------------------------------',  -- 1
  'Wed Dec  2 07:06:28 UTC 2026 - Jane Doe <jane@example.com>',            -- 2
  '',                                                                      -- 3
  '- Third change',                                                        -- 4
  '',                                                                      -- 5
  '-------------------------------------------------------------------',  -- 6
  'Tue Dec  1 10:00:00 UTC 2026 - John Roe <john@example.com>',            -- 7
  '',                                                                      -- 8
  '- Second change',                                                       -- 9
  '  with continuation',                                                   -- 10
  '',                                                                      -- 11
  '-------------------------------------------------------------------',  -- 12
  'Mon Nov 30 09:00:00 UTC 2026 - Ann Poe <ann@example.com>',              -- 13
  '',                                                                      -- 14
  '- First change',                                                        -- 15
  '',                                                                      -- 16
}

local function open()
  vim.cmd('enew!')
  vim.api.nvim_buf_set_lines(0, 0, -1, false, LINES)
  vim.bo.filetype = 'obschanges'
  return vim.api.nvim_get_current_buf()
end

local function line() return vim.api.nvim_win_get_cursor(0)[1] end

describe('entry index', function()
  it('labels entries as <datetime> — <author> in file order', function()
    requires_parser()
    local buf = open()
    eq({
      { label = 'Wed Dec  2 07:06:28 UTC 2026 — Jane Doe', lnum = 1 },
      { label = 'Tue Dec  1 10:00:00 UTC 2026 — John Roe', lnum = 6 },
      { label = 'Mon Nov 30 09:00:00 UTC 2026 — Ann Poe', lnum = 12 },
    }, require('obschanges').entries(buf))
  end)

  it('fills the location list with the entries', function()
    requires_parser()
    open()
    vim.cmd('ObschangesOutline')
    local items = vim.fn.getloclist(0)
    eq(3, #items)
    eq('Tue Dec  1 10:00:00 UTC 2026 — John Roe', items[2].text)
    eq(6, items[2].lnum)
    vim.cmd('lclose')
  end)
end)

describe('entry movement', function()
  it('moves to the next entry', function()
    requires_parser()
    open()
    vim.api.nvim_win_set_cursor(0, { 4, 0 })
    vim.cmd.normal({ ']]', bang = false })
    eq(6, line())
  end)

  it('moves to the start of the current entry, then to the previous one', function()
    requires_parser()
    open()
    vim.api.nvim_win_set_cursor(0, { 9, 3 })
    vim.cmd.normal({ '[[', bang = false })
    eq(6, line())
    vim.cmd.normal({ '[[', bang = false })
    eq(1, line())
  end)

  it('does nothing at the boundaries', function()
    requires_parser()
    open()
    vim.api.nvim_win_set_cursor(0, { 1, 0 })
    vim.cmd.normal({ '[[', bang = false })
    eq(1, line())
    vim.api.nvim_win_set_cursor(0, { 13, 2 })
    vim.cmd.normal({ ']]', bang = false })
    eq(13, line())
  end)

  it('honours counts', function()
    requires_parser()
    open()
    vim.api.nvim_win_set_cursor(0, { 2, 0 })
    vim.cmd.normal({ '2]]', bang = false })
    eq(12, line())
  end)
end)
