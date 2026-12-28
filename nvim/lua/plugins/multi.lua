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

local function is_word_char(c)
  return c ~= "" and c:match("[%w_]") ~= nil
end

local function is_symbol_char(c)
  return c ~= "" and c:match("[%w_%.:%$]") ~= nil
end

-- True for text that is one symbol: identifier characters optionally joined
-- by `->`
local function is_symbol_text(text)
  if not text or text == "" then
    return false
  end
  local stripped = text:gsub("%-%>", "")
  return stripped:match("^[%w_%.:%$]+$") ~= nil
end

-- A match must not be part of a longer word (foo.bar shouldn't match xfoo.bar)
local function boundary_ok(line, start_col, end_col, text)
  if is_word_char(text:sub(1, 1)) and start_col > 1 and is_word_char(line:sub(start_col - 1, start_col - 1)) then
    return false
  end
  if is_word_char(text:sub(-1)) and end_col < #line and is_word_char(line:sub(end_col + 1, end_col + 1)) then
    return false
  end
  return true
end

local function inside_string_or_comment(node)
  while node do
    local kind = node:type()
    if kind:find("string", 1, true) or kind:find("comment", 1, true) then
      return true
    end
    node = node:parent()
  end
  return false
end

-- Symbol at (lnum, col) according to tree-sitter (1-based lnum/col).
-- Second return value is true when the cursor is inside a string/comment, in
-- which case the text fallback must not be used either.
local function treesitter_symbol(bufnr, lnum, col)
  if not pcall(vim.treesitter.get_parser, bufnr) then
    return nil, false
  end
  local ok, node = pcall(vim.treesitter.get_node, { bufnr = bufnr, pos = { lnum - 1, col - 1 } })
  if not ok or not node then
    return nil, false
  end
  if inside_string_or_comment(node) then
    return nil, true
  end
  local text = vim.treesitter.get_node_text(node, bufnr)
  if not is_symbol_text(text) then
    return nil, false
  end
  -- Walk up through member/qualified accesses so a chain is matched whole
  while true do
    local parent = node:parent()
    if not parent then
      break
    end
    local parent_text = vim.treesitter.get_node_text(parent, bufnr)
    if not is_symbol_text(parent_text) then
      break
    end
    node, text = parent, parent_text
  end
  return text, false
end

-- Text fallback: expand from the cursor over symbol characters, including
-- `->` chains, then trim separators that ended up on the edges
local function text_symbol(line, col)
  local c = line:sub(col, col)
  local on_symbol = is_symbol_char(c)
    or (c == "-" and line:sub(col + 1, col + 1) == ">")
    or (c == ">" and line:sub(col - 1, col - 1) == "-")
  if not on_symbol then
    return nil
  end

  local start = col
  while start > 1 do
    local prev = line:sub(start - 1, start - 1)
    if is_symbol_char(prev) then
      start = start - 1
    elseif prev == ">" and line:sub(start - 2, start - 2) == "-" then
      start = start - 2
    else
      break
    end
  end

  local stop = col
  while stop < #line do
    local next_char = line:sub(stop + 1, stop + 1)
    if is_symbol_char(next_char) then
      stop = stop + 1
    elseif next_char == "-" and line:sub(stop + 2, stop + 2) == ">" then
      stop = stop + 2
    else
      break
    end
  end

  local symbol = line:sub(start, stop)
  symbol = symbol:gsub("^[%.:]+", ""):gsub("[%.:]+$", ""):gsub("^%-%>", ""):gsub("%-%>$", "")
  if symbol == "" or not is_symbol_text(symbol) then
    return nil
  end
  return symbol
end

local function symbol_at_cursor()
  local bufnr = vim.api.nvim_get_current_buf()
  local pos = vim.api.nvim_win_get_cursor(0)
  local lnum, col = pos[1], pos[2] + 1

  local ts_symbol, inside_literal = treesitter_symbol(bufnr, lnum, col)
  if ts_symbol then
    return ts_symbol
  end
  if inside_literal then
    return nil
  end
  return text_symbol(vim.api.nvim_get_current_line(), col)
end

-- Literal, case sensitive search for every occurrence of `text`.
-- range = { start_lnum, start_col, end_lnum, end_col } (1-based, inclusive)
local function find_matches(bufnr, text, range, respect_boundaries)
  local matches = {}
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  for lnum, line in ipairs(lines) do
    if not range or (lnum >= range[1] and lnum <= range[3]) then
      local init = 1
      while true do
        local start_col, end_col = line:find(text, init, true)
        if not start_col then
          break
        end
        local ok = not respect_boundaries or boundary_ok(line, start_col, end_col, text)
        if ok and range then
          if lnum == range[1] and start_col < range[2] then
            ok = false
          end
          if lnum == range[3] and end_col > range[4] then
            ok = false
          end
        end
        if ok then
          table.insert(matches, { lnum, start_col, end_col })
        end
        init = end_col + 1
      end
    end
  end
  return matches
end

local function match_containing(matches, lnum, col)
  for idx, match in ipairs(matches) do
    if match[1] == lnum and col >= match[2] and col <= match[3] then
      return idx
    end
  end
end

-- Text and 1-based inclusive columns of a single line visual selection
local function visual_selection()
  local anchor = vim.fn.getpos("v")
  local cursor = vim.fn.getcurpos()
  if anchor[2] ~= cursor[2] then
    return nil
  end
  local lnum = cursor[2]
  local col1, col2 = anchor[3], cursor[3]
  if col1 > col2 then
    col1, col2 = col2, col1
  end
  return vim.fn.getline(lnum):sub(col1, col2), lnum, col1, col2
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
  if is_visual then
    local sel_text, lnum, col1, col2 = visual_selection()
    if not sel_text or sel_text == "" then
      vim.notify("No text selected", vim.log.levels.WARN)
      return nil
    end
    text = sel_text
    visual = { lnum = lnum, col1 = col1, col2 = col2 }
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

  -- Selecting part of a token means the user wants substring matching, so
  -- only enforce word boundaries for whole words
  local respect_boundaries = true
  if visual then
    local line = vim.fn.getline(visual.lnum)
    respect_boundaries = boundary_ok(line, visual.col1, visual.col2, text)
  end

  local matches = find_matches(vim.api.nvim_get_current_buf(), text, range, respect_boundaries)
  if #matches == 0 then
    vim.notify(("No matches for '%s'"):format(text), vim.log.levels.WARN)
    return nil
  end

  return { text = text, visual = visual, matches = matches }
end

local function add_symbol_matches(use_prev_visual_area)
  local ctx = get_search_context(use_prev_visual_area)
  if not ctx then
    return
  end

  local matches = ctx.matches
  local mc = require("multiple-cursors")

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
    local added = 0
    for i, match in ipairs(matches) do
      if i ~= idx then
        mc.add_cursor(match[1], match[2], match[2])
        added = added + 1
      end
    end
    vim.notify(("Added %d cursor%s for '%s'"):format(added, added == 1 and "" or "s", ctx.text), vim.log.levels.INFO)
    return
  end

  -- Visual mode: virtual cursors get the same visual area on every match
  local sel = ctx.visual
  local idx
  for i, match in ipairs(matches) do
    if match[1] == sel.lnum and match[2] == sel.col1 then
      idx = i
      break
    end
  end
  if not idx then
    vim.notify(("No match for '%s' at selection"):format(ctx.text), vim.log.levels.WARN)
    return
  end

  local ok_vc, vc = pcall(require, "multiple-cursors.virtual_cursors")
  if not ok_vc or not vc.add_with_visual_area then
    -- Internal helper moved; fall back to the plugin's own command
    vim.cmd("MultipleCursorsAddMatches")
    return
  end

  mc.init()
  local added = 0
  for i, match in ipairs(matches) do
    if i ~= idx then
      vc.add_with_visual_area(match[1], match[3], match[3], match[1], match[2], false)
      added = added + 1
    end
  end
  select_visual_area(sel.lnum, sel.col1, sel.col2)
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
    for i, match in ipairs(matches) do
      if match[1] == ctx.visual.lnum and match[2] == ctx.visual.col1 then
        idx = i
        break
      end
    end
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
  local ok_vc, vc = pcall(require, "multiple-cursors.virtual_cursors")

  if ctx.visual then
    if add_cursor then
      if not (ok_vc and vc.add_with_visual_area) then
        return
      end
      require("multiple-cursors").init()
      vc.add_with_visual_area(current[1], current[3], current[3], current[1], current[2], true)
    end
    select_visual_area(target[1], target[2], target[3])
    if ok_vc and vc.remove_by_visual_area then
      vc.remove_by_visual_area(target[1], target[2], target[1], target[3])
    end
    return
  end

  if add_cursor then
    require("multiple-cursors").add_cursor(current[1], current[2], current[2])
  end
  vim.fn.cursor({ target[1], target[2], 0, target[2] })
  if ok_vc and vc.remove_by_pos then
    vc.remove_by_pos(target[1], target[2])
  end
end

return {
  {
    "brenton-leighton/multiple-cursors.nvim",
    version = "*",
    opts = {
      -- <leader>a searches the whole buffer, keep the plugin's own commands
      -- consistent with that
      match_visible_only = false,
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
