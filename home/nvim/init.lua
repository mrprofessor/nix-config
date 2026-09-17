-- Basic editing.
vim.g.mapleader = " "
vim.opt.number = true
vim.opt.clipboard = "unnamedplus"
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.undofile = true
vim.opt.cursorline = true
vim.opt.scrolloff = 8
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Use ripgrep for :grep, then :copen / :cnext / :cprev for results.
vim.opt.grepprg = "rg --vimgrep --smart-case"
vim.opt.grepformat = "%f:%l:%c:%m"

-- Use Ghostty's ANSI palette instead of fixed RGB colors.
-- Leaving backgrounds unset preserves the terminal's transparency.
vim.opt.termguicolors = false
local function apply_palette()
  local light = vim.o.background == "light"
  for group, hl in pairs({
    Normal      = {},
    NormalFloat = {},
    Comment     = { ctermfg = 8 },
    Statement   = { ctermfg = 5, bold = true },
    Type        = { ctermfg = 6 },
    Constant    = { ctermfg = 3 },
    PreProc     = { ctermfg = 5 },
    FloatBorder = { ctermfg = 8 },
    Pmenu       = { ctermbg = light and 7 or 8 },
    CursorLine  = { ctermbg = light and 7 or 0 },
    -- Defaults are cterm=reverse, which on a light terminal paints a black bar.
    StatusLine   = { ctermfg = light and 0 or 15, ctermbg = light and 7 or 8 },
    StatusLineNC = { ctermfg = 8, ctermbg = light and 7 or 0 },
    MatchParen  = { reverse = true },
    Visual      = { ctermfg = 15, ctermbg = 8 },
    LineNr      = { ctermfg = 8 },
    NonText     = { ctermfg = 8 },
    Folded      = { ctermfg = 8 },
    SignColumn  = {},
    GitSignsAdd = { ctermfg = 2 },
    GitSignsChange = { ctermfg = 3 },
    GitSignsDelete = { ctermfg = 1 },
  }) do
    vim.api.nvim_set_hl(0, group, hl)
  end
end

apply_palette()
local palette_group = vim.api.nvim_create_augroup("TerminalPalette", { clear = true })
vim.api.nvim_create_autocmd("OptionSet", {
  group = palette_group,
  pattern = "background",
  callback = apply_palette,
  desc = "Follow the terminal's light/dark background",
})
vim.api.nvim_create_autocmd("ColorScheme", {
  group = palette_group,
  callback = apply_palette,
  desc = "Restore terminal palette highlights",
})

-- Plugins are installed by Nix into pack/nix/opt, no plugin manager.

-- Git
vim.opt.signcolumn = "yes"
vim.cmd.packadd("gitsigns.nvim")
require("gitsigns").setup()

-- LSP
-- nvim-lspconfig only supplies server definitions; the servers themselves
-- come from home.packages in neovim.nix.
vim.cmd.packadd("nvim-lspconfig")
vim.lsp.enable({
  "gopls",
})

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local opts = { buffer = args.buf }
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
    vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
    vim.keymap.set("n", "<leader>cf", vim.lsp.buf.format, opts)
  end,
})

-- gofmt on save. gopls does the formatting, so no gofmt binary is needed.
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*.go",
  callback = function()
    vim.lsp.buf.format()
  end,
})

-- Snacks
-- Only the picker and explorer modules are enabled.
vim.cmd.packadd("snacks.nvim")
local snacks = require("snacks")
snacks.setup({
  picker = {
    enabled = true,
    sources = {
      projects = {
        dev = { "~/labs", "~/kai", "~/.config/home-manager" },
        confirm = { "tcd", "picker_files" },
      },
    },
  },
  explorer = { enabled = true },
})

vim.keymap.set("n", "<leader>fp", function() snacks.picker.projects() end, { desc = "Choose project" })
vim.keymap.set("n", "<leader>e", function() snacks.explorer() end, { desc = "File explorer" })
vim.keymap.set("n", "<leader>ff", function() snacks.picker.files() end, { desc = "Find files" })
vim.keymap.set("n", "<leader>fg", function() snacks.picker.grep() end, { desc = "Search project" })
vim.keymap.set("n", "<leader>fb", function() snacks.picker.buffers() end, { desc = "Find buffers" })

-- Floating terminal
vim.keymap.set("n", "<leader>tt", function()
  snacks.terminal(nil, {
    win = {
      position = "float",
      border = true,
      width = 0.6,
      height = 0.7,
    },
  })
end, { desc = "Floating terminal" })
