local function open(name, lines)
  vim.cmd('enew!')
  vim.api.nvim_buf_set_name(0, name)
  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines or { '' })
  vim.cmd('filetype detect')
  return vim.api.nvim_get_current_buf()
end

describe('filetype', function()
  it('detects .changes files', function()
    open('/tmp/foo.changes')
    eq('obschanges', vim.bo.filetype)
  end)

  it('does not detect other files', function()
    open('/tmp/foo.txt')
    eq(false, vim.bo.filetype == 'obschanges')
  end)
end)

describe('grammar association', function()
  it('starts an obschanges parser on the buffer', function()
    requires_parser()
    local buf = open('/tmp/bar.changes')
    vim.cmd('setfiletype obschanges')
    require('obschanges').attach(buf)
    local parser = vim.treesitter.get_parser(buf, nil, { error = false })
    eq('obschanges', parser and parser:lang())
    eq(true, vim.treesitter.highlighter.active[buf] ~= nil)
  end)

  it('reports a missing parser once and does not error', function()
    local obs = require('obschanges')
    local messages = {}
    local orig = vim.notify
    vim.notify = function(msg) messages[#messages + 1] = msg end
    local buf = vim.api.nvim_create_buf(false, true)
    local ok1 = obs.start_parser(buf, 'obschanges_missing')
    local ok2 = obs.start_parser(buf, 'obschanges_missing')
    vim.notify = orig
    eq(false, ok1)
    eq(false, ok2)
    eq(1, #messages)
    eq(true, messages[1]:find('obschanges_missing', 1, true) ~= nil)
  end)
end)
