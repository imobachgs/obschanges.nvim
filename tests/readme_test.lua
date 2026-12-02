describe('README', function()
  it('states conformance to editor-behavior 1.0', function()
    local root = vim.fs.dirname(vim.fs.dirname(debug.getinfo(1, 'S').source:sub(2)))
    local text = table.concat(vim.fn.readfile(root .. '/README.md'), ' ')
    eq(true, text:find('editor%-behavior') ~= nil and text:find('version 1%.0') ~= nil)
  end)

  it('lists every highlight capture', function()
    local root = vim.fs.dirname(vim.fs.dirname(debug.getinfo(1, 'S').source:sub(2)))
    local text = table.concat(vim.fn.readfile(root .. '/README.md'), '\n')
    for _, cap in ipairs({ '@punctuation.delimiter', '@constant', '@number', '@function',
      '@comment.documentation', '@punctuation.special', '@markup.link.label' }) do
      eq(true, text:find(cap, 1, true) ~= nil, cap)
    end
  end)
end)

describe('README reference example', function()
  it('runs as written', function()
    local root = vim.fs.dirname(vim.fs.dirname(debug.getinfo(1, 'S').source:sub(2)))
    local text = table.concat(vim.fn.readfile(root .. '/README.md'), '\n')
    local block = text:match("```lua\n(require%('obschanges'%)%.setup.-)\n```")
    eq(true, block ~= nil)
    assert(loadstring or load)(block)()
    local refs = require('obschanges.references')
    eq('https://bugzilla.novell.com/show_bug.cgi?id=5', refs.resolve('bnc#5'))
    eq('https://tracker.example/7', refs.resolve('abc#7'))
    require('obschanges.config').set({})
  end)
end)

describe('README datetime section', function()
  it('names an existing command and <Plug> mapping', function()
    local root = vim.fs.dirname(vim.fs.dirname(debug.getinfo(1, 'S').source:sub(2)))
    local text = table.concat(vim.fn.readfile(root .. '/README.md'), '\n')
    eq(true, text:find(':ObschangesNow', 1, true) ~= nil)
    eq(2, vim.fn.exists(':ObschangesNow'))
    eq(true, text:find('<Plug>(obschanges-now)', 1, true) ~= nil)
    eq('', vim.fn.maparg('<Plug>(obschanges-now)', 'n') == '' and 'missing' or '')
  end)
end)

describe('README navigation section', function()
  it('lists the keys and commands', function()
    local root = vim.fs.dirname(vim.fs.dirname(debug.getinfo(1, 'S').source:sub(2)))
    local text = table.concat(vim.fn.readfile(root .. '/README.md'), '\n')
    for _, item in ipairs({ ']]', '[[', ':ObschangesOutline', '<Plug>(obschanges-next-entry)',
      '<Plug>(obschanges-prev-entry)', "require('obschanges').entries" }) do
      eq(true, text:find(item, 1, true) ~= nil, item)
    end
    eq(2, vim.fn.exists(':ObschangesOutline'))
  end)
end)
