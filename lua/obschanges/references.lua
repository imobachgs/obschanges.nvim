local config = require('obschanges.config')

local M = {}

M.ns = vim.api.nvim_create_namespace('obschanges_references')

---@param text string
---@return string? url
local function github_url(text)
  local repo, n = text:match('^gh#([^/#]+/[^/#]+)#(%d+)$')
  if repo then
    return ('https://github.com/%s/issues/%s'):format(repo, n)
  end
end

---@param text string
---@return string? url
local function cve_url(text)
  if text:match('^CVE%-%d+%-%d+$') then
    return 'https://www.cve.org/CVERecord?id=' .. text
  end
end

---@type table<string, string|fun(text: string): string?>
M.defaults = {
  bsc = 'https://bugzilla.suse.com/show_bug.cgi?id={id}',
  boo = 'https://bugzilla.opensuse.org/show_bug.cgi?id={id}',
  jsc = 'https://jira.suse.com/browse/{id}',
  gh = github_url,
  CVE = cve_url,
}

--- Split a reference into its prefix and id. Returns nil for text that is not a reference.
---@param text string
---@return string? prefix
---@return string? id
function M.parse(text)
  if text:sub(1, 4) == 'CVE-' then
    return 'CVE', text
  end
  local prefix, id = text:match('^([^#]+)#(.*)$')
  return prefix, id
end

---@param text string
---@param user? table<string, string|function>
---@return string?
function M.resolve(text, user)
  local prefix, id = M.parse(text)
  if not prefix then
    return nil
  end
  user = user or config.options.references or {}
  local target = user[prefix]
  if target == nil then
    target = M.defaults[prefix]
  end
  if type(target) == 'string' then
    return (target:gsub('{id}', function() return id end))
  elseif type(target) == 'function' then
    local ok, url = pcall(target, text)
    if not ok then
      require('obschanges').notify_once(
        'reference-error:' .. prefix .. ':' .. tostring(url),
        ("obschanges.nvim: error resolving '%s': %s"):format(text, tostring(url))
      )
      return nil
    end
    if type(url) == 'string' and url ~= '' then
      return url
    end
  end
  return nil
end

---@param buf integer
---@return TSNode[]
local function reference_nodes(buf)
  local ok, parser = pcall(vim.treesitter.get_parser, buf, 'obschanges')
  if not ok or not parser then
    return {}
  end
  local tree = parser:parse()[1]
  local query = vim.treesitter.query.parse('obschanges', '(reference) @ref')
  local nodes = {}
  for _, node in query:iter_captures(tree:root(), buf) do
    nodes[#nodes + 1] = node
  end
  return nodes
end

--- Return the URL of the reference node under the cursor, if any.
---@param buf integer
---@param pos? {[1]: integer, [2]: integer} (row, col), 0-based; defaults to the cursor
---@return string? url
function M.url_at(buf, pos)
  if not pos then
    local cursor = vim.api.nvim_win_get_cursor(0)
    pos = { cursor[1] - 1, cursor[2] }
  end
  for _, node in ipairs(reference_nodes(buf)) do
    local sr, sc, er, ec = node:range()
    local after_start = pos[1] > sr or (pos[1] == sr and pos[2] >= sc)
    local before_end = pos[1] < er or (pos[1] == er and pos[2] < ec)
    if after_start and before_end then
      return M.resolve(vim.treesitter.get_node_text(node, buf))
    end
  end
end

--- Recreate the `url` extmarks of the buffer.
---@param buf integer
function M.refresh(buf)
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  vim.api.nvim_buf_clear_namespace(buf, M.ns, 0, -1)
  if not config.links_enabled(buf) then
    return
  end
  for _, node in ipairs(reference_nodes(buf)) do
    local url = M.resolve(vim.treesitter.get_node_text(node, buf))
    if url then
      local sr, sc, er, ec = node:range()
      vim.api.nvim_buf_set_extmark(buf, M.ns, sr, sc, { end_row = er, end_col = ec, url = url })
    end
  end
end

local pending = {}

--- Refresh after the current event, coalescing bursts of changes.
---@param buf integer
function M.schedule_refresh(buf)
  if pending[buf] then
    return
  end
  pending[buf] = true
  vim.schedule(function()
    pending[buf] = nil
    M.refresh(buf)
  end)
end

--- Open the URL of the reference at the cursor.
function M.follow()
  local buf = vim.api.nvim_get_current_buf()
  local url = config.links_enabled(buf) and M.url_at(buf) or nil
  if not url then
    vim.notify('obschanges: no reference with a known URL at the cursor', vim.log.levels.WARN)
    return
  end
  vim.ui.open(url)
end

--- Keep the links of a buffer up to date.
---@param buf integer
function M.attach(buf)
  M.refresh(buf)
  local group = vim.api.nvim_create_augroup('obschanges_references_' .. buf, { clear = true })
  vim.api.nvim_create_autocmd({ 'TextChanged', 'TextChangedI' }, {
    group = group,
    buffer = buf,
    callback = function() M.schedule_refresh(buf) end,
  })
  vim.api.nvim_create_autocmd('BufWipeout', {
    group = group,
    buffer = buf,
    callback = function() pcall(vim.api.nvim_del_augroup_by_id, group) end,
  })
  -- Neovim < 0.11 does not read `url` extmarks in `gx`.
  if vim.fn.has('nvim-0.11') == 0 then
    vim.keymap.set('n', 'gx', function()
      if M.url_at(buf) then
        M.follow()
      else
        local target = vim.fn.expand('<cfile>')
        if target ~= '' then
          vim.ui.open(target)
        end
      end
    end, { buffer = buf, desc = 'Follow reference or URL' })
  end
end

--- Refresh every attached buffer, e.g. after the configuration changed.
function M.refresh_all()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == 'obschanges' then
      M.refresh(buf)
    end
  end
end

return M
