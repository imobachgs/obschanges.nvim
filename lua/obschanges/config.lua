local M = {}

--- `references` is a table mapping a prefix to a URL template (`{id}` is replaced by the id) or to
--- a function receiving the whole reference text and returning a URL or nil. Set it to `false` to
--- turn off the links of references (their highlighting is not affected).
---@class obschanges.Config
M.defaults = {
  references = {},
}

---@type obschanges.Config
M.options = vim.deepcopy(M.defaults)

---@param opts? obschanges.Config
function M.set(opts)
  M.options = vim.tbl_deep_extend('force', vim.deepcopy(M.defaults), opts or {})
  -- tbl_deep_extend cannot replace a table by `false`; honour it explicitly.
  if opts and opts.references == false then
    M.options.references = false
  end
end

--- Are reference links enabled for the buffer?
---@param buf integer
---@return boolean
function M.links_enabled(buf)
  if M.options.references == false then
    return false
  end
  return vim.b[buf].obschanges_references ~= false
end

return M
