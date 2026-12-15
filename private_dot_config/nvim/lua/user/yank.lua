vim.api.nvim_create_autocmd('TextYankPost', {
  pattern = '*',
  group = vim.api.nvim_create_augroup('highlight_yank', { clear = true }),
  callback = function()
    -- hl_op replaced on_yank in 0.13 (on_yank is removed in 0.14); keep the fallback for older nvim
    (vim.hl.hl_op or vim.hl.on_yank)({ higroup = "HighlightedyankRegion", timeout = 400 })
  end
})

vim.api.nvim_set_hl(0, 'HighlightedyankRegion', { bg = require('user.colors').highlite })
