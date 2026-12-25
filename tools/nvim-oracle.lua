-- Plays key sequences in a real Neovim and writes down what happened, so our Vim can be compared
-- with it. Run through tools/vim-check.
--
-- Input: one case per line, the text and the keys as JSON strings with a tab between them.
-- Output: one JSON array per case: text, cursor line, cursor byte column, mode, unnamed register.
vim.o.autoindent = false
vim.o.swapfile = false
vim.o.undolevels = 1000
local out = {}
for line in io.lines(vim.env.CASES) do
  local text, keys = line:match('^(.-)\t(.*)$')
  text, keys = vim.json.decode(text), vim.json.decode(keys)
  vim.cmd('enew!')
  -- A new buffer still shares registers, marks and the last change with the one before it.
  for c in ('abcdefghijklmnopqrstuvwxyz0123456789"-'):gmatch('.') do vim.fn.setreg(c, {}) end
  local ul = vim.bo.undolevels
  vim.bo.undolevels = -1
  vim.api.nvim_buf_set_lines(0, 0, -1, false, vim.split(text, '\n', { plain = true }))
  vim.bo.undolevels = ul
  vim.api.nvim_win_set_cursor(0, { 1, 0 })
  -- The dot leaves a mark in Vim's memory that no option clears, so cases have to make their own
  -- change before they use it.
  vim.api.nvim_feedkeys(keys, 'mtx!', false)
  local mode = vim.api.nvim_get_mode().mode
  local at = vim.api.nvim_win_get_cursor(0)
  local lines = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), '\n')
  out[#out + 1] = vim.json.encode({ lines, at[1] - 1, at[2], mode, vim.fn.getreg('"') })
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('<C-\\><C-n>', true, false, true), 'ntx', false)
end
local f = assert(io.open(vim.env.ANSWERS, 'w'))
f:write(table.concat(out, '\n'), '\n')
f:close()
vim.cmd('qa!')
