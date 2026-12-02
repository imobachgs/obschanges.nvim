local SAMPLE = {
  '-------------------------------------------------------------------',
  'Wed Dec  2 07:06:28 UTC 2026 - Jane Doe <jane@example.com>',
  '',
  '- Fix crash (bsc#12345, CVE-2024-12345, bnc#1)',
  '  continuation words here',
  '',
}

-- Returns a list of { capture, text, row, col } for the buffer.
local function captures(lines)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  local parser = vim.treesitter.get_parser(buf, 'obschanges')
  local tree = parser:parse()[1]
  local query = vim.treesitter.query.get('obschanges', 'highlights')
  local out = {}
  for id, node in query:iter_captures(tree:root(), buf) do
    out[#out + 1] = { query.captures[id], vim.treesitter.get_node_text(node, buf), node:range() }
  end
  return out
end

local function capture_of(caps, text)
  for _, c in ipairs(caps) do
    if c[2] == text then return c[1] end
  end
end

describe('highlights', function()
  it('maps every role to its standard capture', function()
    requires_parser()
    local caps = captures(SAMPLE)
    local expected = {
      ['Wed'] = 'constant', ['Dec'] = 'constant', ['UTC'] = 'constant',
      ['2'] = 'number', ['07:06:28'] = 'number', ['2026'] = 'number',
      ['Jane Doe'] = 'function',
      ['<jane@example.com>'] = 'comment.documentation',
      ['- '] = 'punctuation.special',
      ['bsc#12345'] = 'markup.link.label',
      ['CVE-2024-12345'] = 'markup.link.label',
      ['bnc#1'] = 'markup.link.label',
    }
    for text, cap in pairs(expected) do
      eq(cap, capture_of(caps, text), text)
    end
    eq('punctuation.delimiter', capture_of(caps, SAMPLE[1] .. '\n'), 'separator')
    eq('punctuation.delimiter', capture_of(caps, '-'), 'header dash')
  end)

  it('captures nothing in plain text', function()
    requires_parser()
    local styled = {}
    for _, c in ipairs(captures(SAMPLE)) do
      -- item prose is on row 3, its continuation on row 4 (0-based)
      if c[3] == 4 then error('continuation line must have no captures, got ' .. c[2]) end
      if c[3] == 3 then styled[#styled + 1] = c[2] end
    end
    eq({ '- ', 'bsc#12345', 'CVE-2024-12345', 'bnc#1' }, styled)
  end)
end)
