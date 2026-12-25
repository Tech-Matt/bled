-- Plays key sequences in a real Neovim and writes down what happened, so our Vim can be compared
-- with it. Run through tools/vim-check.
--
-- Input: one case per line: the text and the keys as JSON strings, and 0 for a plain Neovim or 1 for
-- Bled's own settings, with tabs between them.
-- Output: one JSON array per case: text, cursor line, cursor byte column, mode, unnamed register.
vim.o.swapfile = false
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.undolevels = 1000
vim.o.more = false
-- Neovim sleeps for a second after each undo so you can read its message. Say we show them ourselves.
vim.ui_attach(vim.api.nvim_create_namespace('quiet'), { ext_messages = true }, function() end)
vim.o.shortmess = vim.o.shortmess .. 'aoOstTWAIcCqFS'
local f = assert(io.open(vim.env.ANSWERS, 'w'))
for line in io.lines(vim.env.CASES) do
  local text, keys, style = line:match('^(.-)\t(.*)\t(.*)$')
  local ours = style == '1'
  vim.o.tabstop, vim.o.shiftwidth = ours and 4 or 8, ours and 4 or 8
  vim.o.expandtab, vim.o.autoindent = ours, ours
  text, keys = vim.json.decode(text), vim.json.decode(keys)
  vim.cmd('enew!')
  -- A new buffer still shares registers, marks and the last change with the one before it.
  for c in ('abcdefghijklmnopqrstuvwxyz0123456789"-'):gmatch('.') do vim.fn.setreg(c, {}) end
  vim.fn.setreg('"', 'reg')
  vim.fn.setcharsearch({ char = '' })
  local ul = vim.bo.undolevels
  vim.bo.undolevels = -1
  -- Neovim treats a file with no lines and one with an empty line differently, and an empty file is
  -- the first kind.
  if text ~= '' then vim.api.nvim_buf_set_lines(0, 0, -1, false, vim.split(text, '\n', { plain = true })) end
  vim.bo.undolevels = ul
  vim.api.nvim_win_set_cursor(0, { 1, 0 })
  -- The dot leaves a mark in Vim's memory that no option clears, so cases have to make their own
  -- change before they use it.
  vim.api.nvim_feedkeys(keys, 'ntx', false)
  local mode = vim.api.nvim_get_mode().mode
  local at = vim.api.nvim_win_get_cursor(0)
  local lines = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), '\n')
  f:write(vim.json.encode({ lines, at[1] - 1, at[2], mode, vim.fn.getreg('"') }), '\n')
  f:flush()
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('<C-\\><C-n>', true, false, true), 'ntx', false)
end
f:close()
vim.cmd('qa!')
