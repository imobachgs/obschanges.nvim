-- Minimal headless test runner: nvim --headless -u NONE -l tests/run.lua [file_pattern]
-- Set OBSCHANGES_PARSER_DIR to a runtime directory containing parser/obschanges.so.
local root = vim.fs.dirname(vim.fs.dirname(vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p')))
vim.opt.runtimepath:prepend(root)
local parser_dir = os.getenv('OBSCHANGES_PARSER_DIR')
if parser_dir and parser_dir ~= '' then
  vim.opt.runtimepath:prepend(parser_dir)
end
vim.cmd('filetype plugin on')
vim.cmd('runtime! plugin/obschanges.lua')

local failures, passed, skipped = {}, 0, 0
local prefix = ''
local skip_reason

local helpers = {}
function helpers.parser_available()
  return require('obschanges').has_parser('obschanges')
end

function describe(name, fn)
  local old = prefix
  prefix = prefix .. name .. ' '
  fn()
  prefix = old
end

function it(name, fn)
  local full = prefix .. name
  local ok, err = pcall(fn)
  if ok then
    passed = passed + 1
  elseif type(err) == 'table' and err.skip then
    skipped = skipped + 1
    print('SKIP ' .. full .. ' (' .. err.skip .. ')')
  else
    failures[#failures + 1] = full .. '\n    ' .. tostring(err)
  end
end

function skip(reason) error({ skip = reason }, 0) end

function eq(expected, actual, msg)
  if not vim.deep_equal(expected, actual) then
    error(string.format('%sexpected %s, got %s', msg and (msg .. ': ') or '', vim.inspect(expected), vim.inspect(actual)), 2)
  end
end

function requires_parser()
  if not helpers.parser_available() then
    skip('obschanges parser not installed; set OBSCHANGES_PARSER_DIR')
  end
end

local pattern = arg and arg[1]
local files = vim.fn.glob(root .. '/tests/*_test.lua', false, true)
table.sort(files)
for _, file in ipairs(files) do
  if not pattern or file:find(pattern, 1, true) then
    local ok, err = pcall(dofile, file)
    if not ok then failures[#failures + 1] = file .. '\n    ' .. tostring(err) end
  end
end

print(string.format('%d passed, %d skipped, %d failed', passed, skipped, #failures))
for _, f in ipairs(failures) do print('FAIL ' .. f) end
os.exit(#failures == 0 and 0 or 1)
