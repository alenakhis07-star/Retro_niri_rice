-- Поддержка Markdown (*.md) в Neovim в стиле Retro Minimal Dark:
-- встроенный рендер заголовков, таблиц, чекбоксов и блоков кода, мягкий перенос строк,
-- marksman LSP и быстрое переключение чекбоксов.

-- Удобный перенос длинных строк только в Markdown-буферах
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("RetroMarkdownOpts", { clear = true }),
  pattern = { "markdown", "markdown.mdx" },
  callback = function(ev)
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.conceallevel = 2

    -- <Space>mx — быстро отметить/снять чекбокс `- [ ]` <-> `- [x]` на текущей строке
    vim.keymap.set("n", "<leader>mx", function()
      local line = vim.api.nvim_get_current_line()
      local updated
      if line:match("%- %[ %]") then
        updated = line:gsub("%- %[ %]", "- [x]", 1)
      elseif line:match("%- %[[xX]%]") then
        updated = line:gsub("%- %[[xX]%]", "- [ ]", 1)
      else
        updated = line:gsub("^(%s*)", "%1- [ ] ", 1)
      end
      vim.api.nvim_set_current_line(updated)
    end, { buffer = ev.buf, desc = "Markdown: переключить чекбокс" })
  end,
})

return {
  -- Красивый ретро-рендер Markdown прямо внутри буфера (поставляется с LazyVim extras.lang.markdown)
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown", "markdown.mdx" },
    opts = {
      render_modes = { "n", "c", "t" },
      heading = {
        enabled = true,
        sign = false,
        icons = { "# ", "## ", "### ", "#### ", "##### ", "###### " },
        backgrounds = {
          "RenderMarkdownH1Bg",
          "RenderMarkdownH2Bg",
          "RenderMarkdownH3Bg",
          "RenderMarkdownH4Bg",
          "RenderMarkdownH5Bg",
          "RenderMarkdownH6Bg",
        },
      },
      code = {
        enabled = true,
        sign = false,
        style = "full",
        width = "block",
        border = "thin",
        left_pad = 1,
        right_pad = 1,
      },
      bullet = {
        enabled = true,
        icons = { "•", "▪", "·", "-" },
      },
      checkbox = {
        enabled = true,
        unchecked = { icon = "[ ] " },
        checked = { icon = "[x] " },
      },
      quote = {
        enabled = true,
        icon = "│",
      },
      pipe_table = {
        enabled = true,
        style = "full",
        preset = "heavy",
      },
      dash = {
        enabled = true,
        icon = "─",
      },
    },
    keys = {
      { "<leader>mp", "<cmd>RenderMarkdown toggle<cr>", ft = "markdown", desc = "Markdown: вкл/выкл рендер" },
    },
  },

  -- LSP marksman для ссылок, заголовков и автодополнения в .md
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        marksman = {},
      },
    },
  },

  -- Подсветка элементов Markdown в палитре Retro Minimal Dark
  {
    "catppuccin/nvim",
    opts = function(_, opts)
      local prev = opts.custom_highlights
      opts.custom_highlights = function(c)
        local hl = type(prev) == "function" and prev(c) or (prev or {})
        hl.RenderMarkdownH1Bg = { bg = c.surface0, fg = c.pink, style = { "bold" } }
        hl.RenderMarkdownH2Bg = { bg = c.surface0, fg = c.teal, style = { "bold" } }
        hl.RenderMarkdownH3Bg = { bg = c.base, fg = c.yellow, style = { "bold" } }
        hl.RenderMarkdownH4Bg = { bg = c.base, fg = c.green, style = { "bold" } }
        hl.RenderMarkdownH5Bg = { bg = c.base, fg = c.blue }
        hl.RenderMarkdownH6Bg = { bg = c.base, fg = c.overlay2 }
        hl.RenderMarkdownCode = { bg = c.surface0 }
        hl.RenderMarkdownCodeInline = { bg = c.surface0, fg = c.teal }
        hl.RenderMarkdownChecked = { fg = c.green, style = { "bold" } }
        hl.RenderMarkdownUnchecked = { fg = c.overlay2 }
        hl.RenderMarkdownBullet = { fg = c.teal }
        hl.RenderMarkdownQuote = { fg = c.overlay2 }
        hl.RenderMarkdownDash = { fg = c.surface2 }
        hl.RenderMarkdownTableHead = { fg = c.pink, style = { "bold" } }
        hl.RenderMarkdownTableRow = { fg = c.surface2 }
        return hl
      end
    end,
  },
}
