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
