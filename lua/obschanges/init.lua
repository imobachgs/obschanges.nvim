local M = {}

M.language = 'obschanges'

local reported = {}

--- Report a message at most once per key.
---@param key string
---@param msg string
---@param level? integer
function M.notify_once(key, msg, level)
  if reported[key] then
    return
  end
  reported[key] = true
  vim.notify(msg, level or vim.log.levels.WARN)
end

---@param lang string
---@return boolean
function M.has_parser(lang)
  -- `language.add` returns nothing on success before Neovim 0.11, and nil/false on failure after.
  local ok, loaded = pcall(vim.treesitter.language.add, lang)
  return ok and loaded ~= false and (pcall(vim.treesitter.language.inspect, lang))
end

--- Start tree-sitter on a buffer. Returns false (after one message) when the parser is missing.
---@param buf integer
---@param lang string
---@return boolean
function M.start_parser(buf, lang)
  if not M.has_parser(lang) then
    M.notify_once(
      'missing-parser:' .. lang,
      ("obschanges.nvim: the '%s' tree-sitter grammar is not installed. "
        .. 'Install it with :TSInstall %s (nvim-treesitter) or see the README.'):format(lang, lang)
    )
    return false
  end
  return pcall(vim.treesitter.start, buf, lang)
end

---@param buf integer
function M.attach(buf)
  if M.start_parser(buf, M.language) then
    require('obschanges.references').attach(buf)
    local entries = require('obschanges.entries')
    vim.keymap.set('n', ']]', function() entries.move(1, vim.v.count1) end,
      { buffer = buf, desc = 'Next entry' })
    vim.keymap.set('n', '[[', function() entries.move(-1, vim.v.count1) end,
      { buffer = buf, desc = 'Previous entry' })
  end
end

--- Entries of a buffer in file order as `{ label, lnum }`, e.g. for a picker.
---@param buf? integer
function M.entries(buf)
  return require('obschanges.entries').list(buf)
end

--- Configure the plugin. See `obschanges.config` for the options.
---@param opts? obschanges.Config
function M.setup(opts)
  require('obschanges.config').set(opts)
  require('obschanges.references').refresh_all()
end

return M
