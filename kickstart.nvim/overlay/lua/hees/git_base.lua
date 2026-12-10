-- Compare with a commit, branch or tag: the gutter signs, ]c / [c, hunk previews and <leader>hd
-- show what changed against the chosen revision instead of the index, live as you type, while
-- the buffer stays the real file (LSP and saving work as usual). Built on kickstart's gitsigns
-- (change_base, and its `:Gitsigns diff <rev>` panel for the list of changed files).
-- Each repository keeps its own base (a branch name means nothing in another one); buffers of
-- other repositories, and those gitsigns' own `:Gitsigns change_base` set, are left alone. Bases
-- are not remembered across restarts.

local util = require 'hees.util'

local M = {}

--- The base set for each repository (by its root, as git spells it).
---@type table<string, string>
local bases = {}

--- The top of the repository `dir` is in, as git (and so gitsigns) spells it: a short 8.3 or
--- differently cased Windows path given names the same root.
---@param dir string
---@return string?
local function toplevel(dir)
  local ok, out = pcall(function() return vim.system({ 'git', '-C', dir, 'rev-parse', '--show-toplevel' }, { text = true }):wait(10000) end)
  if not ok or out.code ~= 0 then return nil end
  return vim.fs.normalize(vim.trim(out.stdout))
end

--- The repository root of the current buffer as gitsigns knows it, or of its folder (the current
--- directory for a buffer with no file).
---@return string?
local function root_of()
  local dict = vim.b.gitsigns_status_dict
  if dict and dict.root then return vim.fs.normalize(dict.root) end
  local file = vim.api.nvim_buf_get_name(0)
  local dir = file ~= '' and vim.fn.isdirectory(vim.fs.dirname(file)) == 1 and vim.fs.dirname(file) or vim.fn.getcwd()
  return toplevel(dir)
end

---@param root string
---@param args string[]
---@return string[]? lines, string? err
local function git(root, args)
  local cmd = vim.list_extend({ 'git', '-C', root }, args)
  local out = vim.system(cmd, { text = true }):wait(10000)
  if out.code ~= 0 then return nil, vim.trim(out.stderr or '') end
  return vim.split(vim.trim(out.stdout or ''), '\n', { trimempty = true })
end

--- Whether `buf` is a file buffer gitsigns compares (not its own revision buffers, a diff panel
--- or a scratch buffer).
---@param buf integer
---@return string? root
local function file_root(buf)
  if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= '' then return nil end
  if vim.api.nvim_buf_get_name(buf):match '^%a[%w+.-]+://' then return nil end
  local dict = vim.b[buf].gitsigns_status_dict
  return dict and dict.root and vim.fs.normalize(dict.root) or nil
end

--- The base revision set for `buf`'s repository, or nil (the index, gitsigns' default).
---@param buf integer?
---@return string?
function M.base(buf)
  if next(bases) == nil then return nil end
  local root = file_root(buf == nil and vim.api.nvim_get_current_buf() or buf == 0 and vim.api.nvim_get_current_buf() or buf)
  return root and bases[root] or nil
end

--- The base set for the repository the current buffer (or the current directory) is in, whatever
--- the buffer: a tree, a panel or no file at all.
---@return string? rev, string? root
local function here()
  local root = root_of()
  return root and bases[root] or nil, root
end

--- What gitsigns compares `buf` with now (nil: the index), and whether that could be read (its
--- cache is internal; if it changes shape, what this module last asked for stands in).
---@param buf integer
---@return string? rev, boolean known
local function revision_of(buf)
  local ok, bcache = pcall(function() return require('gitsigns.cache').cache[buf] end)
  if not ok or type(bcache) ~= 'table' or type(bcache.git_obj) ~= 'table' then return nil, false end
  return bcache.git_obj.revision, true
end

-- Tries per buffer at the base it should have: a change_base made while gitsigns is still
-- attaching the buffer is undone by that attach, so each update (and a moment after each ask)
-- checks again; a base that never takes is said once, not asked for over and over.
local tries = {} ---@type table<integer, { rev: string?, n: integer }>
local MAX_TRIES = 5

--- Give `buf` the base it should have, if it has not got it. Only buffers this module changed go
--- back to the index: a base set with gitsigns' own command stays.
---@param buf integer
local function sync(buf)
  if not file_root(buf) or not vim.api.nvim_buf_is_loaded(buf) then return end
  local want = M.base(buf)
  local asked = vim.b[buf].hees_git_base
  if want == nil and asked == nil then
    tries[buf] = nil
    return
  end
  local have, known = revision_of(buf)
  if known and have == want or not known and asked == want then
    vim.b[buf].hees_git_base = want
    tries[buf] = nil
    return
  end
  local t = tries[buf]
  if not t or t.rev ~= want then
    t = { rev = want, n = 0 }
    tries[buf] = t
  end
  if t.n >= MAX_TRIES then return end
  t.n = t.n + 1
  if t.n == MAX_TRIES then
    vim.notify(('%s: gitsigns does not take %s as its base (its file may not be in it).'):format(vim.fs.basename(vim.api.nvim_buf_get_name(buf)), want or 'the index'), vim.log.levels.WARN)
  end
  if want ~= nil then vim.b[buf].hees_git_base = want end
  vim.api.nvim_buf_call(buf, function()
    require('gitsigns').change_base(want, false, function()
      -- (An attach still going on may undo it without an update to say so: looked at again.)
      vim.defer_fn(function() sync(buf) end, 300)
    end)
  end)
end

--- Bring every attached buffer of `root` to the base set now; later buffers get it as they attach
--- (the GitSignsUpdate autocmd below).
---@param root string
local function apply(root)
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if file_root(buf) == root then
      tries[buf] = nil
      sync(buf)
    end
  end
  vim.cmd.redrawstatus { bang = true }
end

--- Compare `root`'s buffers (the current buffer's repository if not given) with `rev` (a branch,
--- tag, commit or any revision git knows); nil or '' goes back to the index.
---@param rev string?
---@param root string?
---@return boolean ok
function M.set(rev, root)
  root = root and toplevel(root) or root_of()
  if not root then
    vim.notify('Not in a git repository.', vim.log.levels.WARN)
    return false
  end
  if rev == nil or vim.trim(rev) == '' then
    local had = bases[root]
    bases[root] = nil
    apply(root)
    if had then vim.notify('Comparing with the index again (unstaged changes).') end
    return true
  end
  rev = vim.trim(rev)
  -- As gitsigns spells it (~1 and ^ are HEAD's), so what it has can be compared with this.
  if rev:match '^[~^]' then rev = 'HEAD' .. rev end
  local _, err = git(root, { 'rev-parse', '--verify', '--quiet', '--end-of-options', rev .. '^{commit}' })
  if err then
    vim.notify(('No such commit, branch or tag: %s'):format(rev), vim.log.levels.WARN)
    return false
  end
  bases[root] = rev
  apply(root)
  vim.notify(('Comparing with %s: signs, ]c / [c, %s and %s show the changes against it.'):format(rev, util.key_hint '<leader>hp', util.key_hint '<leader>hd'))
  return true
end

--- What the picker offers: the index, HEAD, branches (most recent first), tags, recent commits,
--- and a typed revision.
---@param root string
---@return { label: string, rev: string?, typed: boolean? }[]
function M.choices(root)
  root = toplevel(root) or root
  local current = bases[root]
  local mark = function(rev) return rev == current and '● ' or '  ' end
  local out = {
    { label = (current == nil and '● ' or '  ') .. 'Index (unstaged changes, the default)', rev = nil },
    { label = mark 'HEAD' .. 'HEAD (last commit: staged and unstaged changes)', rev = 'HEAD' },
  }
  -- (The newest 300: a repository with thousands of branches still opens at once.)
  local refs = git(root, { 'for-each-ref', '--sort=-committerdate', '--count=300', '--format=%(refname:short)%09%(committerdate:relative)%09%(contents:subject)%09%(symref)', 'refs/heads', 'refs/remotes' }) or {}
  for _, line in ipairs(refs) do
    local name, when, subject, symref = unpack(vim.split(line, '\t'))
    -- (A remote's HEAD is a name for one of its branches, listed already.)
    if name and (symref == nil or symref == '') then
      table.insert(out, { label = ('%sbranch  %s  (%s) %s'):format(mark(name), name, when or '', subject or ''), rev = name })
    end
  end
  local tags = git(root, { 'for-each-ref', '--sort=-creatordate', '--count=200', '--format=%(refname:short)%09%(creatordate:relative)', 'refs/tags' }) or {}
  for _, line in ipairs(tags) do
    local name, when = unpack(vim.split(line, '\t'))
    if name then table.insert(out, { label = ('%stag     %s  (%s)'):format(mark(name), name, when or ''), rev = name }) end
  end
  local commits = git(root, { 'log', '-n', '200', '--format=%h%x09%cr%x09%s' }) or {}
  for _, line in ipairs(commits) do
    local hash, when, subject = unpack(vim.split(line, '\t'))
    if hash then table.insert(out, { label = ('%scommit  %s  (%s) %s'):format(mark(hash), hash, when or '', subject or ''), rev = hash }) end
  end
  table.insert(out, { label = '  Other revision… (HEAD~3, a hash, main@{yesterday})', typed = true })
  return out
end

--- Pick what to compare with (telescope's list through vim.ui.select: type to filter).
function M.pick()
  local root = root_of()
  if not root then
    vim.notify('Not in a git repository.', vim.log.levels.WARN)
    return
  end
  vim.ui.select(M.choices(root), { prompt = 'Compare with', format_item = function(c) return c.label end }, function(choice)
    if not choice then return end
    if choice.typed then
      vim.ui.input({ prompt = 'Revision: ', default = bases[root] or '' }, function(rev)
        if rev and vim.trim(rev) ~= '' then M.set(vim.trim(rev), root) end
      end)
    else
      M.set(choice.rev, root)
    end
  end)
end

--- The files changed against the base (or HEAD) in gitsigns' panel: a file tree, and a diff of the
--- picked file whose working side is the real buffer.
function M.files()
  local gs = require 'gitsigns'
  if not gs.diff then
    gs.setqflist 'all'
    return
  end
  gs.diff((here()))
end

-- Staging computes the hunk against the index; with another base the hunks are against that
-- revision and `git apply --cached` would put them in the index as they are. Refused until the
-- base is the index again (reset hunk is fine: it brings back the base's lines). Wrapped in
-- gitsigns.actions, which the `gitsigns` module, kickstart's keys and the `:Gitsigns` command all
-- look things up in when called.
local function guard(actions, name)
  local orig = actions[name]
  if type(orig) ~= 'function' then return end
  actions[name] = function(...)
    local rev = M.base()
    if rev then
      vim.notify(('Comparing with %s: staging is off until the base is the index again (%s).'):format(rev, util.key_hint '<leader>hB'), vim.log.levels.WARN)
      return
    end
    return orig(...)
  end
end

local ok_gs, actions = pcall(require, 'gitsigns.actions')
if ok_gs and type(actions) == 'table' then
  guard(actions, 'stage_hunk')
  guard(actions, 'stage_buffer')
  -- A diff with no base given (<leader>hd) is against the one set here: gitsigns would otherwise
  -- open the index's side as editable, filled with the base's text, and :w would stage that.
  local diffthis = actions.diffthis
  if type(diffthis) == 'function' then
    actions.diffthis = function(base, ...)
      if base == nil then base = M.base() end
      return diffthis(base, ...)
    end
  end

  vim.api.nvim_create_autocmd('User', {
    pattern = 'GitSignsUpdate',
    group = vim.api.nvim_create_augroup('hees_git_base', { clear = true }),
    callback = function(args)
      local buf = args.data and args.data.buffer
      -- (Not from inside gitsigns' own update.)
      if buf then vim.schedule(function() sync(buf) end) end
    end,
  })

  vim.keymap.set('n', '<leader>hB', M.pick, { desc = 'git compare with [B]ase: commit, branch or tag' })
  vim.keymap.set('n', '<leader>hF', M.files, { desc = 'git changed [F]iles against the base' })

  -- The statusline's git section says what the buffer is compared with.
  local ok_sl, sl = pcall(require, 'mini.statusline')
  if ok_sl and type(sl.section_git) == 'function' then
    local section_git = sl.section_git
    sl.section_git = function(args)
      local s = section_git(args)
      local rev = M.base()
      if rev and s ~= '' then s = s .. ' vs ' .. rev end
      return s
    end
  end
end

return M
