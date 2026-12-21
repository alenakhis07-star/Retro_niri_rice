-- Поддержка Jupyter Notebooks (*.ipynb) в Neovim без лишних зависимостей (через python3 + nbformat)
-- Открывает .ipynb как Python-файл с ячейками `# %%` / `# %% [markdown]` (работают LSP pyright, ruff, treesitter),
-- а при `:w` аккуратно сохраняет обратно в формат .ipynb.

local py_read = [[
import sys, nbformat
path = sys.argv[1]
try:
    nb = nbformat.read(path, as_version=4)
except Exception:
    nb = nbformat.v4.new_notebook()
out = []
for cell in nb.cells:
    if cell.cell_type == "markdown":
        out.append("# %% [markdown]")
        for line in cell.source.splitlines():
            out.append("# " + line if line else "#")
        out.append("")
    elif cell.cell_type == "code":
        out.append("# %%")
        out.append(cell.source)
        out.append("")
    else:
        out.append("# %% [raw]")
        for line in cell.source.splitlines():
            out.append("# " + line if line else "#")
        out.append("")
if not out:
    out = ["# %%", ""]
sys.stdout.write("\n".join(out))
]]

local py_write = [[
import os, sys, nbformat
path = sys.argv[1]
text = sys.stdin.read()
if os.path.exists(path):
    try:
        nb = nbformat.read(path, as_version=4)
    except Exception:
        nb = nbformat.v4.new_notebook()
else:
    nb = nbformat.v4.new_notebook()

cells = []
cur_type = "code"
cur_lines = []
started = False

def flush():
    global cur_lines
    if not started and not any(l.strip() for l in cur_lines):
        cur_lines = []
        return
    # убираем пустые строки в конце ячейки
    while cur_lines and cur_lines[-1] == "":
        cur_lines.pop()
    if cur_type == "markdown":
        cleaned = [l[2:] if l.startswith("# ") else (l[1:] if l.startswith("#") else l) for l in cur_lines]
        cells.append(nbformat.v4.new_markdown_cell("\n".join(cleaned)))
    elif cur_type == "raw":
        cleaned = [l[2:] if l.startswith("# ") else (l[1:] if l.startswith("#") else l) for l in cur_lines]
        cells.append(nbformat.v4.new_raw_cell("\n".join(cleaned)))
    else:
        cells.append(nbformat.v4.new_code_cell("\n".join(cur_lines)))
    cur_lines = []

for line in text.splitlines():
    s = line.strip()
    if s.startswith("# %%"):
        if started or any(l.strip() for l in cur_lines):
            flush()
        started = True
        if "[markdown]" in s or "[md]" in s:
            cur_type = "markdown"
        elif "[raw]" in s:
            cur_type = "raw"
        else:
            cur_type = "code"
    else:
        cur_lines.append(line)

flush()
nb.cells = cells
nbformat.write(nb, path)
]]

local function get_current_cell_code()
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local cur = vim.api.nvim_win_get_cursor(0)[1]
  local start_l, end_l = 1, #lines
  for i = cur, 1, -1 do
    if lines[i]:match("^%s*#%s*%%%%") then
      start_l = i + 1
      break
    end
  end
  for i = cur + 1, #lines do
    if lines[i]:match("^%s*#%s*%%%%") then
      end_l = i - 1
      break
    end
  end
  local chunk = {}
  for i = start_l, end_l do
    table.insert(chunk, lines[i])
  end
  return table.concat(chunk, "\n")
end

local function run_cell()
  local code = get_current_cell_code()
  local tmp = vim.fn.tempname() .. ".py"
  vim.fn.writefile(vim.split(code, "\n", { plain = true }), tmp)
  Snacks.terminal({ "python3", tmp }, {
    cwd = vim.fn.expand("%:p:h"),
    interactive = true,
    auto_close = false,
    win = { position = "bottom", height = 0.4, keys = { q = "hide" } },
  })
end

local function execute_notebook()
  vim.cmd("silent! write")
  local file = vim.fn.expand("%:p")
  Snacks.terminal({ "jupyter", "nbconvert", "--to", "notebook", "--execute", "--inplace", file }, {
    cwd = vim.fn.expand("%:p:h"),
    interactive = true,
    auto_close = false,
    win = { position = "bottom", height = 0.35, keys = { q = "hide" } },
  })
end

local function open_in_jupyter()
  vim.cmd("silent! write")
  local file = vim.fn.expand("%:p")
  vim.fn.jobstart({ "jupyter", "notebook", file }, { detach = true })
  vim.notify("Открываю ноутбук в Jupyter…", vim.log.levels.INFO, { title = "Jupyter" })
end

-- Автокоманды прозрачного чтения и записи *.ipynb
local grp = vim.api.nvim_create_augroup("RetroJupyterIpynb", { clear = true })

vim.api.nvim_create_autocmd("BufReadCmd", {
  group = grp,
  pattern = "*.ipynb",
  callback = function(ev)
    local file = vim.fn.expand("<afile>:p")
    local res = vim.system({ "python3", "-c", py_read, file }, { text = true }):wait()
    if res.code ~= 0 then
      vim.notify("Ошибка чтения .ipynb: " .. (res.stderr or ""), vim.log.levels.ERROR, { title = "Jupyter" })
      return
    end
    local lines = vim.split(res.stdout or "", "\n", { plain = true })
    vim.api.nvim_buf_set_lines(ev.buf, 0, -1, false, lines)
    vim.bo[ev.buf].filetype = "python"
    vim.bo[ev.buf].modified = false
    vim.b[ev.buf].is_ipynb = true
  end,
})

vim.api.nvim_create_autocmd("BufWriteCmd", {
  group = grp,
  pattern = "*.ipynb",
  callback = function(ev)
    local file = vim.fn.expand("<afile>:p")
    local text = table.concat(vim.api.nvim_buf_get_lines(ev.buf, 0, -1, false), "\n")
    local res = vim.system({ "python3", "-c", py_write, file }, { stdin = text, text = true }):wait()
    if res.code ~= 0 then
      vim.notify("Ошибка сохранения .ipynb: " .. (res.stderr or ""), vim.log.levels.ERROR, { title = "Jupyter" })
      return
    end
    vim.bo[ev.buf].modified = false
    vim.notify("Сохранено: " .. vim.fn.fnamemodify(file, ":t"), vim.log.levels.INFO, { title = "Jupyter" })
  end,
})

return {
  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>j", group = "jupyter (.ipynb)" },
      },
    },
  },
  {
    "LazyVim/LazyVim",
    keys = {
      { "<leader>jc", run_cell, desc = "Jupyter: выполнить текущую ячейку (# %%)" },
      { "<leader>ja", execute_notebook, desc = "Jupyter: выполнить весь .ipynb" },
      { "<leader>jb", open_in_jupyter, desc = "Jupyter: открыть в браузере" },
      { "<leader>jn", "o# %%<CR>", desc = "Jupyter: новая ячейка кода" },
      { "<leader>jm", "o# %% [markdown]<CR># ", desc = "Jupyter: новая markdown-ячейка" },
    },
  },
}
