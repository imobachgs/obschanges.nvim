local refs = require('obschanges.references')
local config = require('obschanges.config')

local function reset() config.set({}) end

describe('reference resolution', function()
  it('resolves the default vectors', function()
    reset()
    local vectors = {
      ['bsc#12345'] = 'https://bugzilla.suse.com/show_bug.cgi?id=12345',
      ['boo#7'] = 'https://bugzilla.opensuse.org/show_bug.cgi?id=7',
      ['jsc#PED-17039'] = 'https://jira.suse.com/browse/PED-17039',
      ['gh#agama-project/agama#42'] = 'https://github.com/agama-project/agama/issues/42',
      ['CVE-2024-12345'] = 'https://www.cve.org/CVERecord?id=CVE-2024-12345',
    }
    for text, url in pairs(vectors) do
      eq(url, refs.resolve(text), text)
    end
  end)

  it('resolves unknown and retired prefixes to nothing', function()
    reset()
    eq(nil, refs.resolve('abc#111'))
    eq(nil, refs.resolve('bnc#1'))
    eq(nil, refs.resolve('fate#1'))
    eq(nil, refs.resolve('no reference'))
  end)

  it('splits prefix and id on the first #', function()
    local prefix, id = refs.parse('jsc#PED-17039')
    eq('jsc', prefix)
    eq('PED-17039', id)
    prefix, id = refs.parse('CVE-2024-12345')
    eq('CVE', prefix)
    eq('CVE-2024-12345', id)
  end)

  it('uses user templates for new prefixes', function()
    config.set({ references = { abc = 'https://tracker.example/{id}' } })
    eq('https://tracker.example/111', refs.resolve('abc#111'))
    eq('https://bugzilla.suse.com/show_bug.cgi?id=1', refs.resolve('bsc#1'))
    reset()
  end)

  it('lets a user mapping override a default', function()
    config.set({ references = { bsc = 'https://mine.example/{id}' } })
    eq('https://mine.example/12345', refs.resolve('bsc#12345'))
    reset()
  end)

  it('replaces every {id} and treats % in ids literally', function()
    config.set({ references = { abc = 'https://x.example/{id}/{id}' } })
    eq('https://x.example/5%1/5%1', refs.resolve('abc#5%1'))
    reset()
  end)

  it('treats prefixes as case sensitive', function()
    reset()
    eq(nil, refs.resolve('BSC#1'))
    eq(nil, refs.resolve('cve-2024-1234'))
  end)

  it('calls function mappings with the whole text', function()
    local seen
    config.set({ references = { abc = function(text) seen = text return 'https://x.example/1' end } })
    eq('https://x.example/1', refs.resolve('abc#111'))
    eq('abc#111', seen)
    reset()
  end)

  it('resolves to nothing when a function returns nil', function()
    config.set({ references = { abc = function() return nil end } })
    eq(nil, refs.resolve('abc#1'))
    reset()
  end)

  it('survives a failing function and reports the error once', function()
    config.set({ references = { zzz = function() error('boom') end } })
    local messages = {}
    local orig = vim.notify
    vim.notify = function(msg) messages[#messages + 1] = msg end
    eq(nil, refs.resolve('zzz#1'))
    eq(nil, refs.resolve('zzz#1'))
    vim.notify = orig
    eq(1, #messages)
    eq(true, messages[1]:find('boom', 1, true) ~= nil)
    reset()
  end)
end)
