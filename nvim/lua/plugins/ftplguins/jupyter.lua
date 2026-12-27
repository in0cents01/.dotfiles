-- ~/.config/nvim/lua/plugins/jupyter.lua
-- Jupyter notebooks, VSCode style:
--   `# %%` cells · F6 run cell · F9 new code cell · outputs inline below the cell
-- molten-nvim runs the kernel and renders output, jupytext.nvim opens .ipynb as python.

local venv = vim.fn.expand("~/.venvs/nvim")
if vim.fn.executable(venv .. "/bin/python") == 1 then
  vim.g.python3_host_prog = vim.g.python3_host_prog or (venv .. "/bin/python")
  if not (vim.env.PATH or ""):find(venv .. "/bin", 1, true) then
    vim.env.PATH = venv .. "/bin:" .. (vim.env.PATH or "") -- so jupytext.nvim finds the `jupytext` CLI
  end
end

local marker = "^#%s*%%" -- `# %%` or `#%%`
local ns = vim.api.nvim_create_namespace("jupyter_cells")

-- An empty .ipynb is not valid JSON, so jupytext can't read it. Seed a minimal
-- notebook first; jupytext's own BufReadCmd (registered later) does the rest.
vim.api.nvim_create_autocmd("BufReadCmd", {
  pattern = "*.ipynb",
  callback = function(ev)
    local path = vim.fn.resolve(vim.fn.expand(ev.match))
    local f = io.open(path, "r")
    local content = f and f:read("*a")
    if f then
      f:close()
    end
    if content and content:match("%S") then
      return
    end
    local out = io.open(path, "w")
    if not out then
      return
    end
    out:write(vim.json.encode({
      cells = {},
      metadata = {
        kernelspec = { display_name = "Python 3", language = "python", name = "python3" },
      },
      nbformat = 4,
      nbformat_minor = 5,
    }))
    out:close()
  end,
})

local function molten_ready()
  local ok, status = pcall(require, "molten.status")
  return ok and status.initialized() ~= ""
end

local function buf_has_kernel()
  local ok, kernels = pcall(vim.fn.MoltenRunningKernels, true)
  return ok and type(kernels) == "table" and #kernels > 0
end

-- MoltenImportOutput warns "No cell outputs to import" on notebooks that have
-- none saved yet, so only call it when the file really carries outputs.
local function nb_has_outputs(path)
  if not path or path == "" then
    return false
  end
  local f = io.open(path, "r")
  if not f then
    return false
  end
  local content = f:read("*a")
  f:close()
  local ok, nb = pcall(vim.json.decode, content or "")
  if not ok or type(nb) ~= "table" or type(nb.cells) ~= "table" then
    return false
  end
  for _, c in ipairs(nb.cells) do
    if type(c) == "table" and type(c.outputs) == "table" and #c.outputs > 0 then
      return true
    end
  end
  return false
end

local function cell_list(buf)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local marks = {}
  for i, line in ipairs(lines) do
    if line:match(marker) then
      marks[#marks + 1] = i
    end
  end
  if #marks == 0 then
    return { { mark = 0, first = 1, last = #lines, code = true } }
  end
  local list = {}
  for n, m in ipairs(marks) do
    local last = (marks[n + 1] or (#lines + 1)) - 1
    while last > m and lines[last]:match("^%s*$") do
      last = last - 1
    end
    list[n] = {
      mark = m,
      first = m + 1,
      last = last,
      code = not lines[m]:find("markdown", 1, true),
    }
  end
  return list
end

local function set_highlights()
  local set = vim.api.nvim_set_hl
  -- colors from the palette in look.lua
  local fg, dim, green, orange = "#dde3e6", "#5f6b73", "#a8d8a0", "#f0b27a"
  local cell_bg, border = "#141b20", "#4a5760"

  set(0, "JupyterBar", { fg = fg })
  set(0, "JupyterCellLine", { bg = cell_bg })
  set(0, "JupyterCellMark", { fg = green, bg = cell_bg })
  set(0, "JupyterCellHint", { fg = dim })
  set(0, "JupyterCellBorder", { fg = border })
  set(0, "MoltenCell", { bg = "#1b242b" })
  set(0, "MoltenVirtualText", { fg = fg })
  set(0, "MoltenOutputWin", { fg = fg, bg = cell_bg })
  set(0, "MoltenOutputBorder", { fg = border })
  set(0, "MoltenOutputBorderSuccess", { fg = green })
  set(0, "MoltenOutputBorderFail", { fg = orange })
end

return {
  {
    "GCBallesteros/jupytext.nvim",
    lazy = false,
    opts = {
      style = "percent",
      output_extension = "py",
      force_ft = "python",
    },
  },
  {
    "benlubas/molten-nvim",
    version = "^1.0.0",
    lazy = false,
    build = ":UpdateRemotePlugins",
    init = function()
      vim.g.molten_auto_open_output = false
      vim.g.molten_virt_text_output = true
      vim.g.molten_wrap_output = true
      vim.g.molten_output_win_max_height = 40
      vim.g.molten_image_provider = "none"
      vim.g.molten_auto_image_popup = true
      vim.g.molten_output_virt_lines = false
      vim.g.molten_use_border_highlights = true
      vim.g.molten_virt_lines_off_by_1 = false
      vim.g.molten_virt_text_max_lines = 100
      vim.g.molten_output_show_more = true
    end,
    config = function()
      set_highlights()
      vim.api.nvim_create_autocmd("ColorScheme", { callback = set_highlights })

      local pending = {} -- buf -> cells waiting for the kernel to start
      local starting = {} -- buf -> MoltenInit already in flight
      local decorate, attach

      local function pick_cell(list)
        local row = vim.api.nvim_win_get_cursor(0)[1]
        local idx = 1
        for n, c in ipairs(list) do
          if c.mark <= row then
            idx = n
          end
        end
        return idx
      end

      local function evaluate(cells_to_run)
        local buf = vim.api.nvim_get_current_buf()
        local runnable = {}
        for _, c in ipairs(cells_to_run) do
          if c.code and c.first <= c.last then
            runnable[#runnable + 1] = c
          end
        end
        if #runnable == 0 then
          return
        end

        local function send(list)
          vim.api.nvim_buf_call(buf, function()
            for _, c in ipairs(list) do
              pcall(vim.fn.MoltenEvaluateRange, c.first, c.last)
            end
          end)
        end

        if buf_has_kernel() then
          return send(runnable)
        end

        pending[buf] = pending[buf] or {}
        vim.list_extend(pending[buf], runnable)
        if starting[buf] then
          return
        end
        starting[buf] = true
        vim.api.nvim_create_autocmd("User", {
          pattern = "MoltenKernelReady",
          once = true,
          callback = function()
            starting[buf] = nil
            local queued = pending[buf] or {}
            pending[buf] = nil
            vim.schedule(function()
              if vim.api.nvim_buf_is_valid(buf) then
                send(queued)
              end
            end)
          end,
        })
        vim.notify("Jupyter: starting python3 kernel…", vim.log.levels.INFO)
        local ok, err = pcall(vim.cmd, "MoltenInit python3")
        if not ok then
          starting[buf] = nil
          pending[buf] = nil
          vim.notify("Jupyter: failed to start kernel: " .. tostring(err), vim.log.levels.ERROR)
        end
      end

      local function run_cell()
        local list = cell_list(0)
        local c = list[pick_cell(list)]
        if not c.code then
          vim.notify("Jupyter: markdown cell — nothing to run", vim.log.levels.INFO)
          return
        end
        evaluate({ c })
      end

      local function run_all()
        evaluate(cell_list(0))
      end

      local function new_cell()
        local list = cell_list(0)
        local c = list[pick_cell(list)]
        local at = c and math.max(c.last, c.mark) or vim.api.nvim_buf_line_count(0)
        vim.api.nvim_buf_set_lines(0, at, at, false, { "", "# %%", "" })
        vim.api.nvim_win_set_cursor(0, { at + 3, 0 })
        vim.cmd("startinsert!")
        vim.schedule(function()
          decorate(vim.api.nvim_get_current_buf())
        end)
      end

      local function run_next()
        local list = cell_list(0)
        local idx = pick_cell(list)
        evaluate({ list[idx] })
        local nxt = list[idx + 1]
        if nxt then
          vim.api.nvim_win_set_cursor(0, { math.min(nxt.mark + 1, vim.api.nvim_buf_line_count(0)), 0 })
        else
          new_cell()
        end
      end

      local function save()
        vim.cmd("write")
      end

      attach = function(buf)
        local map = function(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc, silent = true })
        end
        map({ "n", "i" }, "<F6>", run_cell, "Jupyter: run cell")
        map({ "n", "i" }, "<F7>", run_next, "Jupyter: run cell and go next")
        map({ "n", "i" }, "<F8>", run_all, "Jupyter: run all cells")
        map({ "n", "i" }, "<F9>", new_cell, "Jupyter: new code cell")
        map({ "n", "i" }, "<C-s>", save, "Jupyter: save")
        map("n", "<leader>jo", "<cmd>noautocmd MoltenEnterOutput<cr>", "Jupyter: open output")
        map("n", "<leader>jd", "<cmd>MoltenDelete<cr>", "Jupyter: delete cell output")
        map("n", "<leader>ji", "<cmd>MoltenInterrupt<cr>", "Jupyter: interrupt kernel")
        map("n", "<leader>jr", "<cmd>MoltenRestart!<cr>", "Jupyter: restart kernel")
        map("n", "]c", function()
          vim.fn.search(marker, "W")
        end, "Jupyter: next cell")
        map("n", "[c", function()
          vim.fn.search(marker, "bW")
        end, "Jupyter: previous cell")
      end

      local toolbar = table.concat({
        "%#JupyterBar#",
        "%@v:lua.JupyterRun@ ▶ Run (F6) %X",
        "%#JupyterCellHint# │ %#JupyterBar#",
        "%@v:lua.JupyterNext@ ⏭ Next (F7) %X",
        "%#JupyterCellHint# │ %#JupyterBar#",
        "%@v:lua.JupyterAll@ ⏩ All (F8) %X",
        "%#JupyterCellHint# │ %#JupyterBar#",
        "%@v:lua.JupyterNew@ + Code (F9) %X",
        "%#JupyterCellHint# │ %#JupyterBar#",
        "%@v:lua.JupyterStop@ ■ Stop %X",
        "%#JupyterCellHint# │ %#JupyterBar#",
        "%@v:lua.JupyterRestart@ ↻ Restart %X",
        "%#JupyterBar#%=%#JupyterCellHint# %{v:lua.JupyterStatus()} ",
      })

      decorate = function(buf)
        if not vim.api.nvim_buf_is_valid(buf) or buf ~= vim.api.nvim_get_current_buf() then
          return
        end
        local name = vim.api.nvim_buf_get_name(buf)
        local is_ipynb = name:match("%.ipynb$") ~= nil
        local eligible = vim.bo[buf].buftype == ""
          and (is_ipynb or name:match("%.py$") ~= nil or vim.bo[buf].filetype == "python")
        local win = vim.api.nvim_get_current_win()

        if not eligible then
          if vim.wo[win].winbar == toolbar then
            vim.wo[win].winbar = ""
          end
          return
        end

        vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        local marks, n = {}, 0
        for i, line in ipairs(lines) do
          if line:match(marker) then
            n = n + 1
            marks[n] = i
            local kind = line:find("markdown", 1, true) and "Markdown" or "Code"
            local opts = {
              line_hl_group = "JupyterCellLine",
              end_col = #line,
              hl_group = "JupyterCellMark",
              virt_text = { { "  [" .. n .. "] " .. kind, "JupyterCellHint" } },
              virt_text_pos = "eol",
            }
            if i > 1 then
              opts.virt_lines = { { { string.rep("─", 120), "JupyterCellBorder" } } }
              opts.virt_lines_above = true
            end
            vim.api.nvim_buf_set_extmark(buf, ns, i - 1, 0, opts)
          end
        end
        vim.b[buf].jupyter_marks = marks

        local notebook = n > 0 or is_ipynb
        if notebook and not vim.b[buf].jupyter_maps then
          vim.b[buf].jupyter_maps = true
          attach(buf)
        end
        if notebook then
          if vim.wo[win].winbar ~= toolbar then
            vim.wo[win].winbar = toolbar
          end
        elseif vim.wo[win].winbar == toolbar then
          vim.wo[win].winbar = ""
        end
      end

      -- bring saved outputs back from the .ipynb once a kernel is up
      vim.api.nvim_create_autocmd("User", {
        pattern = "MoltenKernelReady",
        callback = function()
          local buf = vim.api.nvim_get_current_buf()
          local name = vim.api.nvim_buf_get_name(buf)
          if name:match("%.ipynb$") and nb_has_outputs(vim.fn.resolve(name)) then
            vim.schedule(function()
              if vim.api.nvim_buf_is_valid(buf) then
                vim.api.nvim_buf_call(buf, function()
                  pcall(vim.cmd, "silent! MoltenImportOutput")
                end)
              end
            end)
          end
        end,
      })

      -- keep the .ipynb updated with fresh outputs on save
      vim.api.nvim_create_autocmd("BufWritePost", {
        pattern = "*.ipynb",
        callback = function(ev)
          if molten_ready() then
            vim.api.nvim_buf_call(ev.buf, function()
              pcall(vim.cmd, "silent! MoltenExportOutput!")
            end)
          end
        end,
      })

      vim.api.nvim_create_autocmd({ "BufEnter", "BufWinEnter", "WinEnter" }, {
        callback = function()
          decorate(vim.api.nvim_get_current_buf())
        end,
      })
      vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI", "InsertLeave" }, {
        callback = function(a)
          if vim.bo[a.buf].buftype == "" then
            decorate(a.buf)
          end
        end,
      })

      _G.JupyterRun = run_cell
      _G.JupyterNext = run_next
      _G.JupyterAll = run_all
      _G.JupyterNew = new_cell
      _G.JupyterStop = function()
        pcall(vim.cmd, "MoltenInterrupt")
      end
      _G.JupyterRestart = function()
        pcall(vim.cmd, "MoltenRestart!")
      end
      _G.JupyterStatus = function()
        local buf = vim.api.nvim_get_current_buf()
        local marks = vim.b[buf].jupyter_marks or {}
        local row = vim.api.nvim_win_get_cursor(0)[1]
        local idx = 1
        for n, m in ipairs(marks) do
          if m <= row then
            idx = n
          end
        end
        local label = #marks > 0 and ("Cell " .. idx .. "/" .. #marks) or "Notebook"
        local kernel = "○ no kernel"
        local ok, kernels = pcall(vim.fn.MoltenRunningKernels, true)
        if ok and type(kernels) == "table" and #kernels > 0 then
          kernel = "● " .. table.concat(kernels, ", ")
        end
        return label .. "  " .. kernel
      end
    end,
  },
}
