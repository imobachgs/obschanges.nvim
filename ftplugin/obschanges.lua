if vim.b.did_ftplugin then
  return
end
vim.b.did_ftplugin = 1

require('obschanges').attach(vim.api.nvim_get_current_buf())
