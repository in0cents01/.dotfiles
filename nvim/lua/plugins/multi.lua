-- ~/.config/nvim/lua/plugins/multi.lua
--
-- Multiple cursors tuned for editing code.
--
-- <leader>a adds cursors to every occurrence of the whole symbol under the
-- cursor (foo.bar, obj:method, a->b, ns::name, $var, ...). Tree-sitter is used
-- when a parser is available so member/qualified chains work and strings or
-- comments are left alone; otherwise the symbol is expanded from the line
-- text. Matching is literal and case sensitive so `.`, `->` and `::` are not
-- treated as regex operators.

-- Byte lookup tables keep the character scans in the hot paths allocation free
local byte_is_word = {}
local byte_is_symbol = {}
for byte = 0, 127 do
  local is_word = (byte >= 48 and byte <= 57) -- 0-9
    or (byte >= 65 and byte <= 90) -- A-Z
    or (byte >= 97 and byte <= 122) -- a-z
    or byte == 95 -- _
  byte_is_word[byte] = is_word
  byte_is_symbol[byte] = is_word or byte == 46 or byte == 58 or byte == 36 -- . : $
end
local BYTE_DASH = string.byte("-")
local BYTE_GT = string.byte(">")

-- True when the bytes line[start_byte + 1 .. end_byte] (0-based, end exclusive)
-- are one symbol: identifier characters optionally joined by `->`. Scans the
-- line in place, so walking tree-sitter ancestors allocates nothing.
local function is_symbol_range(line, start_byte, end_byte)
  if end_byte <= start_byte then
    return false
  end
  local has_word = false
  local i = start_byte + 1
  while i <= end_byte do
    local b = line:byte(i)
    if byte_is_word[b] then
      has_word = true
    elseif not byte_is_symbol[b] then
      if b == BYTE_DASH and i < end_byte and line:byte(i + 1) == BYTE_GT then
        i = i + 1
      else
        return false
      end
    end
    i = i + 1
  end
  return has_word
end

-- True for text that is one symbol: identifier characters optionally joined
-- by `->`
local function is_symbol_text(text)
  return text ~= nil and is_symbol_range(text, 0, #text)
end

-- A match must not be part of a longer word (foo.bar shouldn't match xfoo.bar)
local function boundary_ok(line, start_col, end_col, text)
  if byte_is_word[text:byte(1)] and start_col > 1 and byte_is_word[line:byte(start_col - 1)] then
    return false
  end
  if byte_is_word[text:byte(#text)] and end_col < #line and byte_is_word[line:byte(end_col + 1)] then
    return false
  end
  return true
end

-- Symbol at (lnum, col) according to tree-sitter (1-based lnum/col).
-- Second return value is true when the cursor is inside a string/comment, in
-- which case the text fallback must not be used either.
local function treesitter_symbol(bufnr, lnum, col, line)
  local ok, parser = pcall(vim.treesitter.get_parser, bufnr)
  if not ok or not parser then
    return nil, false
  end
  -- get_node only sees already parsed trees; parse up front so symbol lookup
  -- works when highlighting is off or has not finished parsing yet
  if not pcall(parser.parse, parser) then
    return nil, false
  end
  local ok_node, node = pcall(vim.treesitter.get_node, { bufnr = bufnr, pos = { lnum - 1, col - 1 } })
  if not ok_node or not node then
    return nil, false
  end

  -- Walk up through member/qualified accesses so a chain is matched whole.
  -- Cursor on a punctuation token (`->`, `.`) starts at a non-symbol node, so
  -- keep climbing until a symbol ancestor is found.
  local row = lnum - 1
  local sym_start, sym_end
  while node do
    local kind = node:type()
    if kind:find("string", 1, true) or kind:find("comment", 1, true) then
      return nil, true
    end
    local start_row, start_col, end_row, end_col = node:range()
    if start_row ~= row or end_row ~= start_row then
      break -- a symbol never spans lines
    end
    if is_symbol_range(line, start_col, end_col) then
      sym_start, sym_end = start_col, end_col
    elseif sym_start then
      break
    end
    node = node:parent()
  end
  if sym_start then
    return line:sub(sym_start + 1, sym_end), false
  end
  return nil, false
end

-- Text fallback: expand from the cursor over symbol characters, including
-- `->` chains, then trim separators that ended up on the edges
local function text_symbol(line, col)
  local byte = line:byte(col)
  local on_symbol = byte_is_symbol[byte]
    or (byte == BYTE_DASH and line:byte(col + 1) == BYTE_GT)
    or (byte == BYTE_GT and line:byte(col - 1) == BYTE_DASH)
  if not on_symbol then
    return nil
  end

  local start = col
  while start > 1 do
    local prev = line:byte(start - 1)
    if byte_is_symbol[prev] then
      start = start - 1
    elseif prev == BYTE_GT and line:byte(start - 2) == BYTE_DASH then
      start = start - 2
    elseif prev == BYTE_DASH and line:byte(start) == BYTE_GT then
      start = start - 1
    else
      break
    end
  end

  local stop = col
  local len = #line
  while stop < len do
    local next_byte = line:byte(stop + 1)
    if byte_is_symbol[next_byte] then
      stop = stop + 1
    elseif next_byte == BYTE_DASH and line:byte(stop + 2) == BYTE_GT then
      stop = stop + 2
    elseif next_byte == BYTE_GT and line:byte(stop) == BYTE_DASH then
      stop = stop + 1
    else
      break
    end
  end

  local symbol = line:sub(start, stop)
  symbol = symbol:gsub("^[%.:]+", ""):gsub("[%.:]+$", ""):gsub("^%-%>", ""):gsub("%-%>$", "")
  if not is_symbol_text(symbol) then
    return nil
  end
  return symbol
end

local function symbol_at_cursor()
  local bufnr = vim.api.nvim_get_current_buf()
  local pos = vim.api.nvim_win_get_cursor(0)
  local lnum, col = pos[1], pos[2] + 1
  local line = vim.api.nvim_get_current_line()

  local ts_symbol, inside_literal = treesitter_symbol(bufnr, lnum, col, line)
  if ts_symbol then
    return ts_symbol
  end
  if inside_literal then
    return nil
  end
  return text_symbol(line, col)
end

-- Literal, case sensitive search for every occurrence of `text`.
-- range = { start_lnum, start_col, end_lnum, end_col } (1-based, inclusive)
local function find_matches(bufnr, text, range, respect_boundaries)
  local matches = {}
  local text_len = #text
  if text_len == 0 then
    return matches
  end
  local first_lnum = range and range[1] or 1
  local last_lnum = range and range[3] or -1
  -- Only read the lines that can contain a match
  local lines = vim.api.nvim_buf_get_lines(bufnr, first_lnum - 1, last_lnum, false)
  -- Word-ness of the first/last search byte is fixed for the whole scan
  local first_word = byte_is_word[text:byte(1)]
  local last_word = byte_is_word[text:byte(text_len)]
  local num_matches = 0
  for i = 1, #lines do
    local line = lines[i]
    local len = #line
    if len >= text_len then
      local lnum = first_lnum + i - 1
      local init = 1
      while true do
        local start_col, end_col = line:find(text, init, true)
        if not start_col then
          break
        end
        local ok = true
        if respect_boundaries then
          if first_word and start_col > 1 and byte_is_word[line:byte(start_col - 1)] then
            ok = false
          elseif last_word and end_col < len and byte_is_word[line:byte(end_col + 1)] then
            ok = false
          end
        end
        if ok and range then
          if lnum == range[1] and start_col < range[2] then
            ok = false
          elseif lnum == range[3] and end_col > range[4] then
            ok = false
          end
        end
        if ok then
          num_matches = num_matches + 1
          matches[num_matches] = { lnum, start_col, end_col }
        end
        init = end_col + 1
      end
    end
  end
  return matches
end

-- One-entry cache for the last search: jumps (`<Leader>Mj` and friends) and
-- repeated <Leader>a resolve the symbol under the cursor to the same text on
-- every press, so caching the match list turns repeated searches into O(log n)
-- lookups instead of rescanning the whole buffer. Any edit bumps the buffer's
-- changedtick and invalidates the cache.
local search_cache = {}
local search_cache_group = vim.api.nvim_create_augroup("MultiSearchCache", { clear = true })
vim.api.nvim_create_autocmd("BufWipeout", {
  group = search_cache_group,
  callback = function(args)
    if search_cache.bufnr == args.buf then
      search_cache = {}
    end
  end,
})

local function find_matches_cached(bufnr, text, range, respect_boundaries)
  local tick = vim.api.nvim_buf_get_changedtick(bufnr)
  local cached = search_cache
  if
    cached.bufnr == bufnr
    and cached.tick == tick
    and cached.text == text
    and cached.respect_boundaries == respect_boundaries
    and cached.range_start == (range and range[1])
    and cached.range_start_col == (range and range[2])
    and cached.range_end == (range and range[3])
    and cached.range_end_col == (range and range[4])
  then
    return cached.matches
  end
  local matches = find_matches(bufnr, text, range, respect_boundaries)
  search_cache = {
    bufnr = bufnr,
    tick = tick,
    text = text,
    respect_boundaries = respect_boundaries,
    range_start = range and range[1],
    range_start_col = range and range[2],
    range_end = range and range[3],
    range_end_col = range and range[4],
    matches = matches,
  }
  return matches
end

-- Matches are sorted by (lnum, start_col) and never overlap, so a binary
-- search replaces the linear scan when there are many matches
local function lower_bound(matches, lnum, col)
  local lo, hi = 1, #matches
  while lo <= hi do
    local mid = math.floor((lo + hi) / 2)
    local match = matches[mid]
    if match[1] < lnum or (match[1] == lnum and match[2] < col) then
      lo = mid + 1
    else
      hi = mid - 1
    end
  end
  return lo
end

local function match_containing(matches, lnum, col)
  local idx = lower_bound(matches, lnum, col)
  local match = matches[idx]
  if match and match[1] == lnum and match[2] == col then
    return idx
  end
  idx = idx - 1
  match = matches[idx]
  if match and match[1] == lnum and col >= match[2] and col <= match[3] then
    return idx
  end
  return nil
end

local function match_starting_at(matches, lnum, col)
  local idx = lower_bound(matches, lnum, col)
  local match = matches[idx]
  if match and match[1] == lnum and match[2] == col then
    return idx
  end
  return nil
end

-- Text, 1-based inclusive columns and word-boundary flag of a single line
-- visual selection. Returns nil plus a reason when the selection can't be used.
local function visual_selection(mode)
  local anchor = vim.fn.getpos("v")
  local cursor = vim.fn.getcurpos()
  if anchor[2] ~= cursor[2] then
    return nil, "Selection must be within a single line"
  end
  local lnum = cursor[2]
  local line = vim.fn.getline(lnum)
  local col1, col2
  if mode == "V" then
    -- Linewise selection searches the line content without surrounding whitespace
    col1 = #(line:match("^%s*") or "")
    col2 = #line - #(line:match("%s*$") or "")
  else
    col1, col2 = anchor[3], cursor[3]
    if col1 > col2 then
      col1, col2 = col2, col1
    end
  end
  if col1 > col2 or col2 < 1 then
    return nil, "No text selected"
  end
  local text = line:sub(col1, col2)
  if text == "" then
    return nil, "No text selected"
  end
  return text, lnum, col1, col2, boundary_ok(line, col1, col2, text)
end

local function select_visual_area(lnum, col1, col2)
  -- visual marks use 0-based columns
  vim.api.nvim_buf_set_mark(0, "<", lnum, col1 - 1, {})
  vim.api.nvim_buf_set_mark(0, ">", lnum, col2 - 1, {})
  vim.cmd("normal! gv")
end

-- Collect the text to search for and its matches.
-- Returns nil (after notifying) when there is nothing to do.
local function get_search_context(use_prev_visual_area)
  local mode = vim.fn.mode()
  local is_visual = mode == "v" or mode == "V" or mode == "\22"

  local text, visual
  local respect_boundaries = true
  if is_visual then
    local sel_text, lnum, col1, col2, whole_word = visual_selection(mode)
    if not sel_text then
      vim.notify(lnum or "No text selected", vim.log.levels.WARN)
      return nil
    end
    text = sel_text
    visual = { lnum = lnum, col1 = col1, col2 = col2 }
    -- Selecting part of a token means the user wants substring matching, so
    -- only enforce word boundaries for whole words
    respect_boundaries = whole_word
  else
    text = symbol_at_cursor()
    if not text then
      vim.notify("No symbol under cursor", vim.log.levels.WARN)
      return nil
    end
  end

  local range
  if use_prev_visual_area then
    local start_mark = vim.api.nvim_buf_get_mark(0, "<")
    local end_mark = vim.api.nvim_buf_get_mark(0, ">")
    if start_mark[1] == 0 or end_mark[1] == 0 then
      vim.notify("No previous visual area", vim.log.levels.WARN)
      return nil
    end
    range = { start_mark[1], start_mark[2] + 1, end_mark[1], end_mark[2] + 1 }
  end

  local matches = find_matches_cached(vim.api.nvim_get_current_buf(), text, range, respect_boundaries)
  if #matches == 0 then
    vim.notify(("No matches for '%s'"):format(text), vim.log.levels.WARN)
    return nil
  end

  return { text = text, visual = visual, matches = matches }
end

-- Cache the plugin's internal virtual-cursor module; the pcall guard keeps the
-- fallbacks below working if that internal path ever moves
local vc_module = nil
local function get_virtual_cursors()
  if vc_module == nil then
    local ok, mod = pcall(require, "multiple-cursors.virtual_cursors")
    vc_module = ok and mod or false
  end
  return vc_module or nil
end

local function add_symbol_matches(use_prev_visual_area)
  local ctx = get_search_context(use_prev_visual_area)
  if not ctx then
    return
  end

  local matches = ctx.matches
  local mc = require("multiple-cursors")
  local vc = get_virtual_cursors()

  if not ctx.visual then
    local pos = vim.api.nvim_win_get_cursor(0)
    local idx = match_containing(matches, pos[1], pos[2] + 1)
    if not idx then
      vim.notify(("No match for '%s' at cursor"):format(ctx.text), vim.log.levels.WARN)
      return
    end
    local current = matches[idx]
    -- Real cursor goes to the start of its symbol so every cursor edits from
    -- the same offset inside the symbol
    vim.fn.cursor({ current[1], current[2], 0, current[2] })
    mc.init()
    local before = vc and vc.get_num_virtual_cursors() or 0
    local added = 0
    for i, match in ipairs(matches) do
      if i ~= idx then
        if vc then
          vc.add(match[1], match[2], match[2], false)
        else
          mc.add_cursor(match[1], match[2], match[2])
          added = added + 1
        end
      end
    end
    if vc then
      added = vc.get_num_virtual_cursors() - before
    end
    vim.notify(("Added %d cursor%s for '%s'"):format(added, added == 1 and "" or "s", ctx.text), vim.log.levels.INFO)
    return
  end

  -- Visual mode: virtual cursors get the same visual area on every match
  local sel = ctx.visual
  local idx = match_starting_at(matches, sel.lnum, sel.col1)
  if not idx then
    vim.notify(("No match for '%s' at selection"):format(ctx.text), vim.log.levels.WARN)
    return
  end

  if not (vc and vc.add_with_visual_area) then
    -- Internal helper moved; fall back to the plugin's own command
    vim.cmd("MultipleCursorsAddMatches")
    return
  end

  mc.init()
  local before = vc.get_num_virtual_cursors()
  for i, match in ipairs(matches) do
    if i ~= idx then
      vc.add_with_visual_area(match[1], match[3], match[3], match[1], match[2], false)
    end
  end
  select_visual_area(sel.lnum, sel.col1, sel.col2)
  local added = vc.get_num_virtual_cursors() - before
  vim.notify(("Added %d cursor%s for '%s'"):format(added, added == 1 and "" or "s", ctx.text), vim.log.levels.INFO)
end

local function jump_symbol(backward, add_cursor)
  local ctx = get_search_context(false)
  if not ctx then
    return
  end
  local matches = ctx.matches
  if #matches < 2 then
    vim.notify(("Only one match for '%s'"):format(ctx.text), vim.log.levels.INFO)
    return
  end

  local idx
  if ctx.visual then
    idx = match_starting_at(matches, ctx.visual.lnum, ctx.visual.col1)
  else
    local pos = vim.api.nvim_win_get_cursor(0)
    idx = match_containing(matches, pos[1], pos[2] + 1)
  end
  if not idx then
    vim.notify(("Cursor is not on a match for '%s'"):format(ctx.text), vim.log.levels.WARN)
    return
  end

  local next_idx = backward and (idx - 1) or (idx + 1)
  if next_idx < 1 then
    next_idx = #matches
  elseif next_idx > #matches then
    next_idx = 1
  end

  local current = matches[idx]
  local target = matches[next_idx]
  local vc = get_virtual_cursors()

  if ctx.visual then
    if add_cursor then
      if not (vc and vc.add_with_visual_area) then
        return
      end
      require("multiple-cursors").init()
      vc.add_with_visual_area(current[1], current[3], current[3], current[1], current[2], true)
    end
    select_visual_area(target[1], target[2], target[3])
    if vc and vc.remove_by_visual_area then
      vc.remove_by_visual_area(target[1], target[2], target[1], target[3])
    end
    return
  end

  if add_cursor then
    require("multiple-cursors").add_cursor(current[1], current[2], current[2])
  end
  vim.fn.cursor({ target[1], target[2], 0, target[2] })
  if vc and vc.remove_by_pos then
    vc.remove_by_pos(target[1], target[2])
  end
end

-- Cursor and selection colors, applied only while multiple cursors are active
local saved_visual, saved_guicursor, saved_minipairs_disable
local colors_active = false
local color_group = vim.api.nvim_create_augroup("MultiColors", { clear = true })
local TAN = { bg = "#dfaf87", fg = "#1e1e1e" }
local SELECTION = { bg = "#005f87" }
local VISUAL_CURSOR = { bg = "#0087af" }

local function hl(name, val)
  vim.api.nvim_set_hl(0, name, val)
end

-- lighter blue cursor at the end of each selection
local function update_cursor_color()
  local visual = vim.fn.mode():match("^[vV\22]")
  hl("MultipleCursorsCursor", visual and VISUAL_CURSOR or TAN)
end

local function apply_colors()
  -- pre_hook can fire again before post_hook; don't clobber the saved state
  if colors_active then
    return
  end
  colors_active = true
  saved_visual = vim.api.nvim_get_hl(0, { name = "Visual", link = true })
  saved_guicursor = vim.o.guicursor

  -- mini.pairs auto-closes brackets/quotes per cursor, which garbles the other
  -- cursors' lines (print( -> print)), so it stays off until cursors exit
  saved_minipairs_disable = vim.g.minipairs_disable
  vim.g.minipairs_disable = true

  hl("MultipleCursorsCursor", TAN)
  hl("MultipleCursorsLockedCursor", TAN)
  hl("MultipleCursorsVisual", SELECTION)
  hl("MultipleCursorsLockedVisual", SELECTION)
  hl("Visual", SELECTION)
  hl("MultiMainCursor", { bg = "#006800", fg = "#ffffff" })
  if not vim.o.guicursor:find("MultiMainCursor", 1, true) then
    vim.opt.guicursor:append("n-v:block-MultiMainCursor")
  end

  vim.api.nvim_create_autocmd("ModeChanged", {
    group = color_group,
    callback = update_cursor_color,
  })
end

local function restore_colors()
  if not colors_active then
    return
  end
  colors_active = false
  vim.api.nvim_clear_autocmds({ group = color_group })
  vim.o.guicursor = saved_guicursor
  hl("Visual", saved_visual)
  vim.g.minipairs_disable = saved_minipairs_disable
  saved_visual, saved_guicursor, saved_minipairs_disable = nil, nil, nil
end

return {
  {
    "brenton-leighton/multiple-cursors.nvim",
    version = "*",
    opts = {
      -- <leader>a searches the whole buffer, keep the plugin's own commands
      -- consistent with that
      match_visible_only = false,
      pre_hook = apply_colors,
      post_hook = restore_colors,
    },
    keys = {
      { "<C-Down>", "<Cmd>MultipleCursorsAddDown<CR>", mode = { "n", "i", "x" }, desc = "Add cursor and move down" },
      { "<C-Up>", "<Cmd>MultipleCursorsAddUp<CR>", mode = { "n", "i", "x" }, desc = "Add cursor and move up" },
      {
        "<C-LeftMouse>",
        "<Cmd>MultipleCursorsMouseAddDelete<CR>",
        mode = { "n", "i" },
        desc = "Add or remove cursor at click",
      },

      {
        "<Leader>a",
        function()
          add_symbol_matches(false)
        end,
        mode = { "n", "x" },
        desc = "Add cursors to symbol matches",
      },
      {
        "<Leader>A",
        function()
          add_symbol_matches(true)
        end,
        mode = { "n", "x" },
        desc = "Add cursors to symbol matches in previous visual area",
      },
      { "<Leader>m", "<Cmd>MultipleCursorsAddVisualArea<CR>", mode = "x", desc = "Add cursors to visual area lines" },

      {
        "<Leader>Mn",
        function()
          jump_symbol(false, true)
        end,
        mode = "n",
        desc = "Add cursor and jump to next match",
      },
      {
        "<Leader>Mp",
        function()
          jump_symbol(true, true)
        end,
        mode = "n",
        desc = "Add cursor and jump to previous match",
      },
      {
        "<Leader>Mj",
        function()
          jump_symbol(false, false)
        end,
        mode = "n",
        desc = "Jump to next match",
      },
      {
        "<Leader>Mk",
        function()
          jump_symbol(true, false)
        end,
        mode = "n",
        desc = "Jump to previous match",
      },
      {
        "<Leader>Ml",
        function()
          require("multiple-cursors").lock()
        end,
        mode = { "n", "x" },
        desc = "Toggle lock virtual cursors",
      },
      {
        "<Leader>M|",
        function()
          require("multiple-cursors").align()
        end,
        mode = "n",
        desc = "Align cursors",
      },
    },
  },
  {
    "folke/which-key.nvim",
    optional = true,
    opts = {
      spec = {
        { "<leader>M", group = "multiple cursors" },
      },
    },
  },
  -- shows the keys you press; turn on with :Screenkey
  { "NStefan002/screenkey.nvim", version = "*", lazy = false },
}
