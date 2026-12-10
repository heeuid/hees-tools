-- Hover and peek: what a symbol is, and its code, in a floating window.
--
-- K (hover) shows what the language server says about the symbol: its type, signature and docs,
-- in a bordered window at most 60% of the screen wide and half of it high; K again moves into it to scroll (as
-- Neovim's own K). The server decides what hover says: for a table, lua_ls lists the field names
-- (`open: function`), never a function's body.
--
-- grp (peek definition, as VS Code's Alt+F12) shows the code where the symbol is defined: the
-- whole function, table or class (treesitter finds where it ends; the doc comment right above it
-- is included), in a floating window that takes the focus. It scrolls, folds (za / zc / zo, or
-- click the fold column) and is highlighted as the source is. <CR> or a double-click goes to that
-- line in the file, q / <Esc> or leaving the window closes it.

local M = {}

M.max_lines = 500 -- longest definition shown; the rest is left out with a note
M.plain_lines = 40 -- without a treesitter parser, this many lines from the definition

local function editor_size() return vim.o.columns, vim.o.lines - vim.o.cmdheight end

local function hover_opts()
  local cols, lines = editor_size()
  return { border = 'rounded', max_width = math.max(40, math.floor(cols * 0.6)), max_height = math.max(8, math.floor(lines * 0.5)) }
end

local function can(method, buf)
  for _, c in ipairs(vim.lsp.get_clients { bufnr = buf or 0 }) do
    if c:supports_method(method) then return true end
  end
  return false
end

--- K: the server's hover in a bordered, size-limited window. Without a server that answers hover,
--- K does what it did before (keywordprg).
function M.hover()
  if not can 'textDocument/hover' then
    -- (A count only when one was typed: `:Man` reads it as the section.)
    vim.cmd('normal! ' .. (vim.v.count > 0 and vim.v.count or '') .. 'K')
    return
  end
  vim.lsp.buf.hover(hover_opts())
end

-- [[ Where the definition starts and ends ]]

--- The lines (0-based, inclusive) of the definition at `row`, `col` in `buf`: the largest syntax
--- node starting on that line (the whole statement, function, field or class; not the block it
--- is the first statement of), with the comments right above it. Without a parser: M.plain_lines
--- lines from `row`.
---@return integer first, integer last
function M.definition_range(buf, row, col)
  local count = vim.api.nvim_buf_line_count(buf)
  local plain_last = math.min(count - 1, row + M.plain_lines - 1)
  local ft = vim.bo[buf].filetype
  if ft == '' then ft = vim.filetype.match { buf = buf } or '' end
  local lang = vim.treesitter.language.get_lang(ft)
  local ok, parser = pcall(vim.treesitter.get_parser, buf, lang, { error = false })
  if not ok or not parser then return row, plain_last end
  local tree = parser:parse()[1]
  if not tree then return row, plain_last end
  local root = tree:root()
  local node = root:named_descendant_for_range(row, col, row, col)
  if not node or node == root then return row, plain_last end
  while true do
    local parent = node:parent()
    if not parent or parent == root or parent:start() ~= row then break end
    -- A body (a function's block, a class's body, a list of fields) starts on its first
    -- statement's line: that statement is the definition, not the whole body.
    local t = parent:type()
    if t:find('block', 1, true) or t:find('body', 1, true) or t:find('_list$') or t == 'compound_statement' then break end
    node = parent
  end
  local first, _, last, last_col = node:range()
  if last_col == 0 and last > first then last = last - 1 end -- a node ending at the start of the next line
  local prev = node:prev_named_sibling()
  while prev and prev:type():find('comment', 1, true) and select(3, prev:range()) == first - 1 do
    first = prev:start()
    prev = prev:prev_named_sibling()
  end
  return first, last
end

-- [[ The peek window ]]

local function close(win)
  if win and vim.api.nvim_win_is_valid(win) then pcall(vim.api.nvim_win_close, win, true) end
end

--- Show `loc` ({ uri, range }) in a floating window.
---@param loc { uri: string, range: lsp.Range }
---@param encoding string the client's offset encoding, to go to the location
function M.show(loc, encoding)
  local path = vim.uri_to_fname(loc.uri)
  local src = vim.uri_to_bufnr(loc.uri)
  vim.fn.bufload(src)
  local row = loc.range.start.line
  local col = vim.str_byteindex(vim.api.nvim_buf_get_lines(src, row, row + 1, false)[1] or '', encoding, loc.range.start.character, false)
  local first, whole_last = M.definition_range(src, row, col)
  local last = math.min(whole_last, first + M.max_lines - 1)
  local lines = vim.api.nvim_buf_get_lines(src, first, last + 1, false)
  if last < whole_last then table.insert(lines, ('… (%d more lines: <CR> opens the file)'):format(whole_last - last)) end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = 'wipe'
  local ft = vim.bo[src].filetype
  if ft == '' then ft = vim.filetype.match { buf = src } or '' end
  -- Highlighted as the source, without setting 'filetype' (that would attach language servers to
  -- this scratch buffer).
  local lang = vim.treesitter.language.get_lang(ft)
  local highlighted = lang and pcall(vim.treesitter.start, buf, lang)
  if not highlighted then vim.bo[buf].syntax = ft end

  local cols, rows = editor_size()
  local width = 20
  for _, l in ipairs(lines) do
    width = math.max(width, vim.fn.strdisplaywidth(l))
  end
  width = math.min(width + 3, cols - 4) -- + fold column and a little air
  local height = math.min(#lines, math.max(5, math.floor(rows * 0.6)))
  -- Below the cursor line, or above it when there is more room there (as Neovim's hover): never
  -- over the line peeked from. (+ 2: the border.)
  local at = vim.fn.win_screenpos(0)[1] + vim.fn.winline() - 1
  local below, above = rows - at - 1, at - 1
  local up = height + 2 > below and above > below
  height = math.max(1, math.min(height, (up and above or below) - 2))
  local title = (' %s:%d '):format(vim.fn.fnamemodify(path, ':~:.'), row + 1)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = 'cursor',
    anchor = up and 'SW' or 'NW',
    row = up and 0 or 1,
    col = 0,
    width = width,
    height = height,
    border = 'rounded',
    title = title,
    title_pos = 'left',
    footer = ' <CR> go to · za fold · q close ',
    footer_pos = 'right',
    style = 'minimal',
  })
  vim.wo[win].foldcolumn = '1'
  vim.wo[win].foldenable = true
  vim.wo[win].foldlevel = 99 -- everything open; za / zc fold
  if highlighted then
    vim.wo[win].foldmethod = 'expr'
    vim.wo[win].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
  else
    vim.wo[win].foldmethod = 'indent'
  end
  vim.wo[win].cursorline = true
  vim.wo[win].wrap = false
  pcall(vim.api.nvim_win_set_cursor, win, { row - first + 1, 0 })
  vim.b[buf].hees_peek = { path = path, row = row }

  local function go()
    local line = vim.api.nvim_win_get_cursor(win)[1]
    close(win)
    local target = math.min(first + line - 1, vim.api.nvim_buf_line_count(src) - 1)
    vim.lsp.util.show_document({ uri = loc.uri, range = { start = { line = target, character = 0 }, ['end'] = { line = target, character = 0 } } }, encoding, { focus = true })
  end
  local function map(lhs, fn) vim.keymap.set('n', lhs, fn, { buffer = buf, nowait = true, silent = true, desc = 'peek: ' .. lhs }) end
  map('<CR>', go)
  map('<2-LeftMouse>', go)
  map('q', function() close(win) end)
  map('<Esc>', function() close(win) end)
  vim.api.nvim_create_autocmd('WinLeave', { buffer = buf, once = true, callback = function() vim.schedule(function() close(win) end) end })
  return win, buf
end

local function first_location(result)
  local list = vim.islist(result) and result or { result }
  for _, l in ipairs(list) do
    local uri = l.targetUri or l.uri
    local range = l.targetSelectionRange or l.range or l.targetRange
    if uri and range then return { uri = uri, range = range } end
  end
end

--- grp: peek the definition of the symbol under the cursor.
function M.peek()
  local method = can 'textDocument/definition' and 'textDocument/definition' or (can 'textDocument/declaration' and 'textDocument/declaration')
  if not method then
    vim.notify('Peek definition: no language server here', vim.log.levels.INFO)
    return
  end
  local win = vim.api.nvim_get_current_win()
  vim.lsp.buf_request_all(0, method, function(client) return vim.lsp.util.make_position_params(win, client.offset_encoding) end, function(results)
    if vim.api.nvim_get_current_win() ~= win then return end -- moved on before the answer came
    for id, r in pairs(results or {}) do
      local loc = r.result and first_location(r.result)
      if loc then
        local client = vim.lsp.get_client_by_id(id)
        M.show(loc, client and client.offset_encoding or 'utf-16')
        return
      end
    end
    local err = vim.iter(pairs(results or {})):map(function(_, r) return r.err and r.err.message end):find(function(m) return m ~= nil end)
    vim.notify('Peek definition: ' .. (err or 'no definition found (the server may still be loading the workspace)'), vim.log.levels.INFO)
  end)
end

vim.keymap.set('n', 'grp', M.peek, { desc = 'LSP: [P]eek definition (scroll, fold, <CR> go)' })

-- K is Neovim's buffer-local hover map, set when a server attaches (where 'keywordprg' is not the
-- buffer's own and no K is mapped); ours takes its place, after it, and nowhere else: K stays
-- keywordprg, the user's or a plugin's K wherever Neovim would leave it.
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('hees-peek', { clear = true }),
  callback = function(ev)
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(ev.buf) then return end
      -- (The buffer attached to, which may not be the current one.)
      vim.api.nvim_buf_call(ev.buf, function()
        local cur = vim.fn.maparg('K', 'n', false, true)
        local default = cur.buffer == 1 and (cur.desc == 'vim.lsp.buf.hover()' or cur.callback == M.hover)
        if default then vim.keymap.set('n', 'K', M.hover, { buffer = ev.buf, desc = 'LSP: hover (K again: into it, to scroll)' }) end
      end)
    end)
  end,
})

return M
