-- Retro Minimal Dark: оформление и «почти IDE» для C/C++, Python, Bash и др.
return {
  -- Тема: catppuccin, перекрашенный в палитру Retro Minimal Dark (единый стиль с niri, waybar и kitty)
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "mocha",
      transparent_background = false,
      term_colors = true,
      float = { transparent = false, solid = false },
      color_overrides = {
        mocha = {
          rosewater = "#edeae0",
          flamingo  = "#c8c4b8",
          pink      = "#d6d2c4",
          mauve     = "#a882b8",
          red       = "#c94c5b",
          maroon    = "#de6b78",
          peach     = "#d89c60",
          yellow    = "#d4a24c",
          green     = "#7fb883",
          teal      = "#5ea8a7",
          sky       = "#7bc2c1",
          sapphire  = "#7aa2d4",
          blue      = "#6b8fc9",
          lavender  = "#b8b4a8",
          text      = "#dcd8cc",
          subtext1  = "#c8c4b8",
          subtext0  = "#a8a59b",
          overlay2  = "#9e9b91",
          overlay1  = "#7c7f87",
          overlay0  = "#5c606b",
          surface2  = "#3e414a",
          surface1  = "#25282e",
          surface0  = "#1a1c20",
          base      = "#111214",
          mantle    = "#111214",
          crust     = "#0c0d0f",
        },
      },
      custom_highlights = function(c)
        return {
          Normal                = { fg = c.text, bg = c.base },
          NormalNC              = { fg = c.text, bg = c.base },
          NormalFloat           = { fg = c.text, bg = c.surface0 },
          FloatBorder           = { fg = c.overlay2, bg = c.surface0 },
          FloatTitle            = { fg = c.base, bg = c.pink, style = { "bold" } },
          WinSeparator          = { fg = c.surface2 },
          CursorLine            = { bg = c.surface0 },
          CursorLineNr          = { fg = c.pink, style = { "bold" } },
          LineNr                = { fg = c.overlay0 },
          Visual                = { bg = c.surface2, fg = c.rosewater },
          Search                = { bg = c.yellow, fg = c.base },
          IncSearch             = { bg = c.pink, fg = c.base, style = { "bold" } },
          Pmenu                 = { bg = c.surface0, fg = c.text },
          PmenuSel              = { bg = c.pink, fg = c.base, style = { "bold" } },
          PmenuBorder           = { fg = c.overlay2, bg = c.surface0 },
          BlinkCmpMenu          = { bg = c.surface0, fg = c.text },
          BlinkCmpMenuBorder    = { fg = c.overlay2, bg = c.surface0 },
          BlinkCmpMenuSelection = { bg = c.pink, fg = c.base, style = { "bold" } },
          BlinkCmpDocBorder     = { fg = c.overlay2, bg = c.surface0 },
          StatusLine            = { fg = c.text, bg = c.surface0 },
          StatusLineNC          = { fg = c.overlay1, bg = c.crust },
          TabLine               = { fg = c.overlay1, bg = c.surface0 },
          TabLineSel            = { fg = c.base, bg = c.pink, style = { "bold" } },
          TabLineFill           = { bg = c.base },
          NeoTreeNormal         = { fg = c.text, bg = c.base },
          NeoTreeNormalNC       = { fg = c.text, bg = c.base },
          NeoTreeWinSeparator   = { fg = c.surface2, bg = c.base },
          SnacksDashboardHeader = { fg = c.pink },
          SnacksDashboardKey    = { fg = c.teal, style = { "bold" } },
          SnacksDashboardIcon   = { fg = c.overlay2 },
          SnacksDashboardDesc   = { fg = c.text },
          SnacksDashboardFooter = { fg = c.overlay1 },
          WhichKeyBorder        = { fg = c.overlay2, bg = c.surface0 },
          WhichKeyNormal        = { bg = c.surface0 },
        }
      end,
      integrations = {
        blink_cmp = true,
        mason = true,
        which_key = true,
        snacks = { enabled = true },
        neotree = true,
        treesitter = true,
      },
    },
  },
  { "LazyVim/LazyVim", opts = { colorscheme = "catppuccin-mocha" } },

  -- Плоский ретро-статусбар lualine без скруглённых «пузырей»
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      opts.options = vim.tbl_deep_extend("force", opts.options or {}, {
        section_separators = { left = "", right = "" },
        component_separators = { left = "|", right = "|" },
        theme = {
          normal = {
            a = { bg = "#d6d2c4", fg = "#111214", gui = "bold" },
            b = { bg = "#1a1c20", fg = "#dcd8cc" },
            c = { bg = "#111214", fg = "#7c7f87" },
          },
          insert = {
            a = { bg = "#5ea8a7", fg = "#111214", gui = "bold" },
            b = { bg = "#1a1c20", fg = "#dcd8cc" },
            c = { bg = "#111214", fg = "#7c7f87" },
          },
          visual = {
            a = { bg = "#d4a24c", fg = "#111214", gui = "bold" },
            b = { bg = "#1a1c20", fg = "#dcd8cc" },
            c = { bg = "#111214", fg = "#7c7f87" },
          },
          replace = {
            a = { bg = "#c94c5b", fg = "#111214", gui = "bold" },
            b = { bg = "#1a1c20", fg = "#dcd8cc" },
            c = { bg = "#111214", fg = "#7c7f87" },
          },
          command = {
            a = { bg = "#7fb883", fg = "#111214", gui = "bold" },
            b = { bg = "#1a1c20", fg = "#dcd8cc" },
            c = { bg = "#111214", fg = "#7c7f87" },
          },
          inactive = {
            a = { bg = "#1a1c20", fg = "#7c7f87" },
            b = { bg = "#1a1c20", fg = "#7c7f87" },
            c = { bg = "#111214", fg = "#5c606b" },
          },
        },
      })
    end,
  },

  -- Острые 1px рамки у which-key
  {
    "folke/which-key.nvim",
    opts = {
      win = { border = "single" },
    },
  },

  -- языковые серверы: Bash (+ C/C++ и Python приходят из extras)
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        bashls = { filetypes = { "sh", "bash", "zsh" } },
      },
    },
  },

  -- инструменты Mason: форматтеры, линтеры, отладчики, tree-sitter
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = {
        "bash-language-server", "shellcheck", "shfmt",
        "clang-format", "codelldb",
        "ruff", "debugpy",
        "tree-sitter-cli",
      },
      ui = { border = "single" },
    },
  },

  -- форматирование при сохранении
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        sh = { "shfmt" }, bash = { "shfmt" },
        c = { "clang_format" }, cpp = { "clang_format" },
        python = { "ruff_format" },
      },
    },
  },

  -- подсветка синтаксиса
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "bash", "c", "cpp", "python", "lua", "vim", "vimdoc", "json", "jsonc", "yaml", "toml",
        "markdown", "markdown_inline", "cmake", "make", "kdl", "rasi", "css", "ini", "regex", "diff",
      },
    },
  },

  -- автодополнение: строгие 1px single-рамки
  {
    "saghen/blink.cmp",
    opts = {
      completion = {
        documentation = { auto_show = true, auto_show_delay_ms = 200, window = { border = "single" } },
        menu = { border = "single" },
        ghost_text = { enabled = true },
      },
      signature = { enabled = true, window = { border = "single" } },
    },
  },

  -- строгий ретро-экран приветствия snacks.nvim
  {
    "folke/snacks.nvim",
    opts = {
      dashboard = {
        preset = {
          header = [[
┌──────────────────────────────────┐
│  RETRO MINIMAL DARK  ::  NEOVIM  │
└──────────────────────────────────┘]],
        },
      },
      win = { border = "single" },
    },
  },
}
