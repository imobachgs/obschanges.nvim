if vim.g.loaded_obschanges then
  return
end
vim.g.loaded_obschanges = true

vim.filetype.add({ extension = { changes = 'obschanges' } })

-- Let `:TSInstall obschanges` work for users of nvim-treesitter (main branch).
vim.api.nvim_create_autocmd('User', {
  pattern = 'TSUpdate',
  group = vim.api.nvim_create_augroup('obschanges_ts_parser', { clear = true }),
  callback = function()
    local ok, parsers = pcall(require, 'nvim-treesitter.parsers')
    if ok then
      parsers.obschanges = {
        install_info = { url = 'https://github.com/imobachgs/tree-sitter-obschanges' },
      }
    end
  end,
})

vim.api.nvim_create_user_command('ObschangesFollow', function()
  require('obschanges.references').follow()
end, { desc = 'Open the URL of the reference at the cursor' })

vim.keymap.set('n', '<Plug>(obschanges-follow)', function()
  require('obschanges.references').follow()
end, { desc = 'Open the URL of the reference at the cursor' })

-- No key is bound to this command by default; bind it yourself, e.g. to <Plug>(obschanges-now).
vim.api.nvim_create_user_command('ObschangesNow', function()
  require('obschanges.timestamp').update()
end, { desc = 'Set the datetime of the entry at the cursor to the current UTC time' })

vim.keymap.set('n', '<Plug>(obschanges-now)', function()
  require('obschanges.timestamp').update()
end, { desc = 'Set the datetime of the entry at the cursor to the current UTC time' })
