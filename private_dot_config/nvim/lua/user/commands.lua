-- toggle LSP autoformat
vim.api.nvim_create_user_command('Format', 'let b:format=1', {})
vim.api.nvim_create_user_command('NoFormat', 'let b:format=0', {})

-- preview the current markdown buffer in the default browser
-- same steps as the `ql` zsh helper: render the file to HTML with the QLMarkdown CLI, then open it
-- (Quick Look does not run JavaScript, so Mermaid diagrams would stay as plain text;
-- here Mermaid loads from the CDN, so diagrams need internet)
-- nvim's shell is bash, so it can't call the zsh function
local qlmarkdown_cli = '/Applications/QLMarkdown.app/Contents/Resources/qlmarkdown_cli'
vim.api.nvim_create_user_command('Ql', function()
  if vim.bo.filetype ~= 'markdown' then
    vim.notify('Ql: not a markdown buffer', vim.log.levels.WARN)
    return
  end
  local file = vim.api.nvim_buf_get_name(0)
  if file == '' or vim.fn.filereadable(file) == 0 then
    vim.notify('Ql: buffer has no file on disk', vim.log.levels.WARN)
    return
  end
  if vim.fn.executable(qlmarkdown_cli) == 0 then
    vim.notify('Ql: QLMarkdown CLI not found at ' .. qlmarkdown_cli, vim.log.levels.ERROR)
    return
  end
  if vim.bo.modified then
    vim.notify('Ql: buffer has unsaved changes; preview shows the saved file', vim.log.levels.WARN)
  end
  local tmpdir = vim.env.TMPDIR or '/tmp'
  local out = string.format('%s/ql-%d-%s.html', tmpdir:gsub('/$', ''), vim.fn.getpid(), vim.fn.fnamemodify(file, ':t:r'))
  vim.fn.jobstart({ qlmarkdown_cli, '--inline-images', 'on', '-o', out, file }, {
    on_exit = function(_, code)
      if code == 0 then
        vim.fn.jobstart({ 'open', out }, { detach = true })
      else
        vim.notify('Ql: qlmarkdown_cli failed (exit ' .. code .. ')', vim.log.levels.ERROR)
      end
    end,
  })
end, { desc = 'Preview current markdown file as HTML in the browser (QLMarkdown)' })
