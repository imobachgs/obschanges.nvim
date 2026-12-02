local refs = require('obschanges.references')
local config = require('obschanges.config')

local HEADER = {
  '-------------------------------------------------------------------',
  'Wed Dec  2 07:06:28 UTC 2026 - Jane Doe <jane@example.com>',
  '',
}

local function open(item)
  vim.cmd('enew!')
  local lines = vim.list_extend(vim.deepcopy(HEADER), { item or '- Fix bsc#12345 and bnc#1 plain', '' })
  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
  vim.bo.filetype = 'obschanges'
  return vim.api.nvim_get_current_buf()
end

local function urls(buf)
  local out = {}
  for _, m in ipairs(vim.api.nvim_buf_get_extmarks(buf, refs.ns, 0, -1, { details = true })) do
    out[#out + 1] = m[4].url
  end
  return out
end

local function stub_open()
  local opened = {}
  local orig = vim.ui.open
  vim.ui.open = function(url) opened[#opened + 1] = url end
  return opened, function() vim.ui.open = orig end
end

local function capture_notify()
  local messages = {}
  local orig = vim.notify
  vim.notify = function(msg) messages[#messages + 1] = msg end
  return messages, function() vim.notify = orig end
end

-- Column of `needle` (0-based) in line `row` (1-based) of the current buffer.
local function col(row, needle)
  return vim.api.nvim_buf_get_lines(0, row - 1, row, false)[1]:find(needle, 1, true) - 1
end

describe('reference links', function()
  it('marks resolvable references with a url extmark and skips unresolved ones', function()
    requires_parser()
    config.set({})
    local buf = open()
    eq({ 'https://bugzilla.suse.com/show_bug.cgi?id=12345' }, urls(buf))
  end)

  it('follows edits and mapping changes', function()
    requires_parser()
    config.set({})
    local buf = open()
    vim.api.nvim_buf_set_text(buf, 3, col(4, 'bsc#12345'), 3, col(4, 'bsc#12345') + 3, { 'abc' })
    vim.cmd('doautocmd TextChanged')
    vim.wait(200, function() return #urls(buf) == 0 end)
    eq({}, urls(buf))
    require('obschanges').setup({ references = { abc = 'https://tracker.example/{id}' } })
    eq({ 'https://tracker.example/12345' }, urls(buf))
    config.set({})
  end)

  it('removes all links when references are disabled', function()
    requires_parser()
    local buf = open()
    require('obschanges').setup({ references = false })
    eq({}, urls(buf))
    config.set({})
    refs.refresh(buf)
    vim.b[buf].obschanges_references = false
    refs.refresh(buf)
    eq({}, urls(buf))
  end)

  it('follows the reference at the cursor with the command', function()
    requires_parser()
    config.set({})
    local buf = open()
    local opened, restore = stub_open()
    vim.api.nvim_win_set_cursor(0, { 4, col(4, 'bsc#12345') + 2 })
    vim.cmd('ObschangesFollow')
    restore()
    eq({ 'https://bugzilla.suse.com/show_bug.cgi?id=12345' }, opened)
    eq(buf, vim.api.nvim_get_current_buf())
  end)

  it('opens the URL with the native gx gesture', function()
    requires_parser()
    if vim.fn.has('nvim-0.11') == 0 then skip('needs Neovim 0.11') end
    config.set({})
    open()
    local opened, restore = stub_open()
    vim.api.nvim_win_set_cursor(0, { 4, col(4, 'bsc#12345') })
    vim.cmd.normal({ 'gx', bang = false })
    restore()
    eq({ 'https://bugzilla.suse.com/show_bug.cgi?id=12345' }, opened)
  end)

  it('reports and opens nothing for unresolved references and plain text', function()
    requires_parser()
    config.set({})
    open()
    local opened, restore = stub_open()
    local messages, restore_notify = capture_notify()
    vim.api.nvim_win_set_cursor(0, { 4, col(4, 'bnc#1') })
    vim.cmd('ObschangesFollow')
    vim.api.nvim_win_set_cursor(0, { 4, col(4, 'plain') })
    vim.cmd('ObschangesFollow')
    restore()
    restore_notify()
    eq({}, opened)
    eq(2, #messages)
    eq(true, messages[1]:find('no reference with a known URL', 1, true) ~= nil)
  end)

  it('does not follow when links are disabled', function()
    requires_parser()
    open()
    require('obschanges').setup({ references = false })
    local opened, restore = stub_open()
    local _, restore_notify = capture_notify()
    vim.api.nvim_win_set_cursor(0, { 4, col(4, 'bsc#12345') })
    vim.cmd('ObschangesFollow')
    restore()
    restore_notify()
    eq({}, opened)
    config.set({})
  end)
end)
