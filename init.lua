-- ============================================================================
-- Title: init.lua
-- Description: Lean & modern Neovim configuration (Python, C/C++, Shell)
-- Author: Sebastian Sonntag
-- License: MIT
-- ============================================================================

-- Set leader keys before all mappings and plugins
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- ============================================================================
-- 1. Options & UI
-- ============================================================================
local opt = vim.opt

-- Line numbers & appearance
opt.number = true
opt.relativenumber = true
opt.numberwidth = 5
opt.cursorline = true
opt.signcolumn = "yes"
opt.colorcolumn = "81"
opt.scrolloff = 5
opt.smoothscroll = true
opt.termguicolors = true
opt.background = "dark"
opt.cmdheight = 1
opt.laststatus = 3 -- Global statusline across all splits

-- Line wrapping & whitespace display
opt.wrap = true
opt.linebreak = true
opt.breakindent = true
opt.list = true
opt.listchars = { eol = "¬", tab = "▸ ", trail = "~", extends = ">", precedes = "<" }

-- Indentation (Default: 2 spaces, Python is set to 4 via FileType)
opt.tabstop = 2
opt.shiftwidth = 2
opt.softtabstop = 0
opt.expandtab = true
opt.shiftround = true
opt.smartindent = true
opt.joinspaces = false
opt.matchpairs:append("<:>")

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true
opt.inccommand = "nosplit"

-- Splits, diffs & buffers
opt.splitbelow = true
opt.splitright = true
opt.diffopt:append({ "vertical", "internal", "algorithm:patience" })
opt.hidden = true
opt.autoread = true
opt.mouse = "a"
opt.backspace = { "eol", "start", "indent" }
opt.whichwrap:append("<,>,h,l")

-- Folding (Tree-sitter based, open by default)
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldlevel = 99
opt.foldlevelstart = 99

-- Backup, undo & history
opt.undofile = true
opt.undolevels = 1000
opt.undoreload = 10000
opt.history = 1000

-- Clipboard (Linux, macOS & Windows)
opt.clipboard = "unnamedplus"

-- Completion & timing
opt.completeopt = { "menu", "menuone", "noselect" }
opt.shortmess:append("c")
opt.timeoutlen = 400
opt.updatetime = 250
opt.fileformats = { "unix", "dos", "mac" }
opt.wildignore = { "*.o", "*~", "*.pyc", "__pycache__/*" }

-- ============================================================================
-- 2. Plugin Manager (lazy.nvim bootstrapping)
-- ============================================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- Theme (One Dark)
  {
    "navarasu/onedark.nvim",
    priority = 1000,
    config = function()
      require("onedark").setup({ style = "dark" })
      require("onedark").load()
    end,
  },

  -- Statusline
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = { theme = "onedark", globalstatus = true },
      sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch", "diff", "diagnostics" },
        lualine_c = { { "filename", path = 1 } },
        lualine_x = { "encoding", "fileformat", "filetype" },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
    },
  },

  -- File manager as a regular buffer (replaces NERDTree & vim-eunuch)
  {
    "stevearc/oil.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      default_file_explorer = true,
      view_options = { show_hidden = true },
    },
  },

  -- Central fuzzy finder (files, grep, buffers, symbols, diagnostics, git)
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make", cond = vim.fn.executable("make") == 1 },
    },
    config = function()
      local telescope = require("telescope")
      telescope.setup({
        defaults = {
          file_ignore_patterns = { "%.git/", "__pycache__/", "%.o$" },
        },
      })
      pcall(telescope.load_extension, "fzf")
    end,
  },

  -- Syntax highlighting, indentation & folding
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup({
        ensure_installed = {
          "c", "cpp", "cmake", "python", "bash",
          "lua", "vim", "vimdoc", "markdown", "markdown_inline", "json", "yaml",
        },
        highlight = { enable = true },
        indent = { enable = true },
      })
    end,
  },

  -- LSP & tool installer (C/C++, Python, Shell, Lua)
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      { "williamboman/mason.nvim", opts = {} },
      {
        "williamboman/mason-lspconfig.nvim",
        opts = {
          ensure_installed = { "clangd", "pyright", "ruff", "bashls", "lua_ls" },
          automatic_enable = false,
        },
      },
    },
    config = function()
      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            diagnostics = { globals = { "vim" } },
            workspace = { checkThirdParty = false },
          },
        },
      })

      vim.lsp.config("clangd", {
        cmd = { "clangd", "--background-index", "--clang-tidy", "--header-insertion=iwyu" },
      })

      vim.lsp.enable({ "clangd", "pyright", "ruff", "bashls", "lua_ls" })

      vim.diagnostic.config({
        virtual_text = { prefix = "●" },
        severity_sort = true,
        float = { border = "rounded" },
      })
    end,
  },

  -- Auto-formatting on save (Ruff, clang-format, shfmt)
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    opts = {
      formatters_by_ft = {
        python = { "ruff_organize_imports", "ruff_format" },
        c = { "clang-format" },
        cpp = { "clang-format" },
        sh = { "shfmt" },
        bash = { "shfmt" },
      },
      format_on_save = {
        timeout_ms = 500,
        lsp_format = "fallback",
      },
    },
  },

  -- Autocompletion (using native vim.snippet without snippet bloat)
  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
    },
    config = function()
      local cmp = require("cmp")
      cmp.setup({
        snippet = {
          expand = function(args) vim.snippet.expand(args.body) end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<CR>"] = cmp.mapping.confirm({ select = false }),
          ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            elseif vim.snippet.active({ direction = 1 }) then
              vim.snippet.jump(1)
            else
              fallback()
            end
          end, { "i", "s" }),
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            elseif vim.snippet.active({ direction = -1 }) then
              vim.snippet.jump(-1)
            else
              fallback()
            end
          end, { "i", "s" }),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "path" },
        }, {
          { name = "buffer" },
        }),
      })
    end,
  },

  -- Git integration
  { "tpope/vim-fugitive" },
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "" },
      },
    },
  },

  -- Essential editing tools
  { "tpope/vim-surround" },
  { "tpope/vim-repeat" },
  { "junegunn/vim-easy-align", keys = { { "ga", "<Plug>(EasyAlign)", mode = { "n", "x" } } } },
  { "mbbill/undotree", cmd = "UndotreeToggle" },
  { "vim-test/vim-test" },
  { "lervag/vimtex", ft = { "tex", "plaintex" } },
}, {
  checker = { enabled = false },
  change_detection = { notify = false },
})

-- ============================================================================
-- 3. Keybindings
-- ============================================================================
local map = vim.keymap.set

-- Fast saving & quitting
map("n", "<leader>w", "<cmd>w!<CR>", { desc = "Save file" })
map("n", "<leader>q", "<cmd>q!<CR>", { desc = "Close window" })
map("n", "<leader>x", "<cmd>x<CR>", { desc = "Save & quit" })

-- Buffer management
map("n", "<leader>k", "<cmd>bd<CR>", { desc = "Close buffer" })
map("n", "<leader>K", "<cmd>bd!<CR>", { desc = "Force close buffer" })
map("n", "<leader>ba", "<cmd>%bd!<CR>", { desc = "Close all buffers" })
map("n", "<leader>bn", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<leader>bN", "<cmd>bprevious<CR>", { desc = "Previous buffer" })

-- Change working directory
map("n", "<leader>cd", "<cmd>cd %:p:h<CR><cmd>pwd<CR>", { desc = "Set CWD to current file" })

-- Clipboard shortcuts
map({ "n", "v" }, "<leader>y", '"+y', { desc = "Yank to system clipboard" })
map("n", "<leader>Y", '"+yg_', { desc = "Yank to end of line to clipboard" })
map("n", "<leader>yy", '"+yy', { desc = "Yank line to clipboard" })
map({ "n", "v" }, "<leader>p", '"+p', { desc = "Paste from clipboard" })
map({ "n", "v" }, "<leader>P", '"+P', { desc = "Paste before cursor from clipboard" })

-- Navigation & editing
map("n", "0", "^", { desc = "First non-blank character" })
map("n", "^", "0", { desc = "Column 1 (true start of line)" })
map("i", "kj", "<Esc>", { desc = "Exit insert mode" })
map("n", "_", "<cmd>nohlsearch<CR>", { silent = true, desc = "Clear search highlight" })
map("v", "p", '"_dP', { desc = "Replace selection without overwriting register" })
map("v", "<", "<gv", { desc = "Indent and keep selection" })
map("v", ">", ">gv", { desc = "Outdent and keep selection" })

-- Terminal mode escape
map("t", "<Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- QWERTZ definition navigation
map("n", "ü", vim.lsp.buf.definition, { desc = "Go to definition" })
map("n", "Ü", "<C-o>", { desc = "Jump back" })

-- Visual-mode search with * and #
local function visual_search(direction)
  vim.cmd('noau normal! "vy"')
  local text = vim.fn.escape(vim.fn.getreg("v"), "\\/.*$^~[]")
  text = text:gsub("\n", "\\n")
  vim.fn.setreg("/", text)
  vim.opt.hlsearch = true
  vim.cmd("normal! " .. direction)
end
map("v", "*", function() visual_search("n") end, { silent = true, desc = "Search selection forward" })
map("v", "#", function() visual_search("N") end, { silent = true, desc = "Search selection backward" })

-- Catch common command-line typos
vim.cmd([[
  cnoreabbrev Q q
  cnoreabbrev Q! q!
  cnoreabbrev W w
  cnoreabbrev Wq wq
  cnoreabbrev w!! w !sudo tee > /dev/null %
]])

-- File explorer (Oil), Telescope hub, Undotree & tests
map("n", "-", "<cmd>Oil<CR>", { desc = "Open parent directory" })
map("n", "<C-n>", "<cmd>Oil<CR>", { desc = "Open directory" })
map("n", "<C-p>", "<cmd>Telescope find_files<CR>", { desc = "Find files" })
map("n", "<C-b>", "<cmd>Telescope buffers<CR>", { desc = "Find open buffers" })
map("n", "<leader>fg", "<cmd>Telescope live_grep<CR>", { desc = "Live grep across project" })
map("n", "<leader>fs", "<cmd>Telescope lsp_document_symbols<CR>", { desc = "Document symbols" })
map("n", "<leader>fd", "<cmd>Telescope diagnostics<CR>", { desc = "Diagnostics (errors & warnings)" })
map("n", "<leader>gc", "<cmd>Telescope git_commits<CR>", { desc = "Git commit history" })
map("n", "<leader>u", "<cmd>UndotreeToggle<CR>", { desc = "Toggle undo tree" })

map("n", "<leader>t", "<cmd>TestNearest<CR>", { silent = true })
map("n", "<leader>T", "<cmd>TestFile<CR>", { silent = true })
map("n", "<leader>a", "<cmd>TestSuite<CR>", { silent = true })
map("n", "<leader>l", "<cmd>TestLast<CR>", { silent = true })
map("n", "<leader>g", "<cmd>TestVisit<CR>", { silent = true })

-- ============================================================================
-- 4. LSP Keybindings (active only when a language server attaches)
-- ============================================================================
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
  callback = function(ev)
    local opts = { buffer = ev.buf }
    map("n", "gd", vim.lsp.buf.definition, opts)
    map("n", "gD", vim.lsp.buf.declaration, opts)
    map("n", "gr", vim.lsp.buf.references, opts)
    map("n", "gi", vim.lsp.buf.implementation, opts)
    map("n", "K", vim.lsp.buf.hover, opts)
    map("n", "<leader>rn", vim.lsp.buf.rename, opts)
    map("n", "<leader>ca", vim.lsp.buf.code_action, opts)
    map("n", "<leader>F", function() require("conform").format({ async = true }) end, opts)
    map("n", "<leader>gh", "<cmd>LspClangdSwitchSourceHeader<CR>", opts)
    map("n", "[d", function() vim.diagnostic.jump({ count = -1 }) end, opts)
    map("n", "]d", function() vim.diagnostic.jump({ count = 1 }) end, opts)
  end,
})

-- ============================================================================
-- 5. Helper Functions & Autocommands
-- ============================================================================
local general_group = vim.api.nvim_create_augroup("UserGeneralAutocmds", { clear = true })

-- Briefly highlight yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
  group = general_group,
  callback = function() vim.highlight.on_yank({ timeout = 250 }) end,
})

-- Restore last cursor position when opening a file
vim.api.nvim_create_autocmd("BufReadPost", {
  group = general_group,
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    local lcount = vim.api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Strip trailing whitespace on save (except in Markdown!)
vim.api.nvim_create_autocmd("BufWritePre", {
  group = general_group,
  pattern = "*",
  callback = function()
    if vim.bo.filetype == "markdown" or not vim.bo.modifiable then return end
    local pos = vim.api.nvim_win_get_cursor(0)
    vim.cmd([[%s/\s\+$//e]])
    vim.api.nvim_win_set_cursor(0, pos)
  end,
})

-- Filetype-specific settings
vim.api.nvim_create_autocmd("FileType", {
  group = general_group,
  pattern = "python",
  callback = function()
    vim.opt_local.tabstop = 4
    vim.opt_local.shiftwidth = 4
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = general_group,
  pattern = { "markdown", "tex", "text" },
  callback = function()
    vim.opt_local.spell = true
    vim.opt_local.spelllang = "en_us"
  end,
})

-- Close help and quickfix windows with 'q'
vim.api.nvim_create_autocmd("FileType", {
  group = general_group,
  pattern = { "help", "qf" },
  callback = function()
    map("n", "q", "<cmd>bd<CR>", { buffer = true, silent = true })
  end,
})

-- Disable automatic comment continuation on newline
vim.api.nvim_create_autocmd("BufEnter", {
  group = general_group,
  callback = function() vim.opt_local.formatoptions:remove({ "c", "r", "o" }) end,
})

-- Automatically rebalance split sizes on terminal resize
vim.api.nvim_create_autocmd("VimResized", {
  group = general_group,
  command = "wincmd =",
})

-- Toggle foldcolumn (<leader>f)
local last_fold_width = 4
map("n", "<leader>f", function()
  if vim.wo.foldcolumn ~= "0" then
    last_fold_width = tonumber(vim.wo.foldcolumn) or 4
    vim.wo.foldcolumn = "0"
  else
    vim.wo.foldcolumn = tostring(last_fold_width)
  end
end, { desc = "Toggle foldcolumn" })

-- Toggle spellcheck (<leader>s) & fix last error (<leader>sp)
map("n", "<leader>s", function()
  vim.opt_local.spell = not vim.opt_local.spell:get()
  vim.opt_local.spelllang = "en_us"
  print("Spellcheck: " .. (vim.opt_local.spell:get() and "ON" or "OFF"))
end, { silent = true, desc = "Toggle spellcheck" })

map("n", "<leader>sp", "mm[s1z=`m", { desc = "Fix last spelling error" })

-- :Tig command in a split terminal
vim.api.nvim_create_user_command("Tig", function()
  vim.cmd("belowright new")
  vim.fn.jobstart("tig status", {
    term = true,
    on_exit = function()
      if vim.api.nvim_buf_is_valid(0) then vim.cmd("bwipeout!") end
    end,
  })
  vim.cmd("startinsert")
end, {})
