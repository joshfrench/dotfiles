vim.o.autoread = true

local function checktime()
  if vim.fn.mode() == 'c' or vim.fn.getcmdwintype() ~= '' then return end
  vim.cmd('silent! checktime')
end

vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter', 'TermLeave', 'CursorHold', 'CursorHoldI' }, {
  callback = checktime,
})

-- CursorHold fires once per keypress, so it misses edits that land while idle
vim.uv.new_timer():start(1000, 1000, vim.schedule_wrap(checktime))
