-- ~/.config/nvim/init.lua (minimal, NERDTree + git + clangd using vim.lsp.config)
-- all local names use snake_case

-- bootstrap lazy.nvim -------------------------------------------------------
local lazy_path = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazy_path) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    lazy_path,
  })
end
vim.opt.rtp:prepend(lazy_path)

-- plugins -------------------------------------------------------------------
require("lazy").setup({
  -- NERDTree (you asked for NERDTree)
  {
    "preservim/nerdtree",
    config = function()
      -- nerdtree config (minimal)
      vim.g.NERDTreeQuitOnOpen = 1          -- close tree when opening a file
      vim.g.NERDTreeShowHidden = 1         -- show hidden files
      -- keymap to toggle NERDTree
      vim.keymap.set("n", "<C-n>", ":NERDTreeToggle<CR>", { noremap = true, silent = true })
    end,
  },

  -- git integration
  { "tpope/vim-fugitive" },

  -- optional: statusline (kept minimal, remove if you don't want it)
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("lualine").setup({})
    end,
  },
  {
  "hrsh7th/nvim-cmp",
  dependencies = {
    "hrsh7th/cmp-nvim-lsp",      -- connect cmp to LSP (clangd)
    "hrsh7th/cmp-buffer",        -- completion from current buffer
    "hrsh7th/cmp-path",          -- file path completion
    "hrsh7th/cmp-cmdline",       -- cmdline completion
  },
  config = function()
    local cmp = require("cmp")
    cmp.setup({
      snippet = { expand = function() end },  -- no snippet engine for now
      mapping = {
        ["<Tab>"] = cmp.mapping.select_next_item({ behavior = cmp.SelectBehavior.Insert }),
        ["<S-Tab>"] = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Insert }),
        ["<CR>"] = cmp.mapping.confirm({ select = true }),
      },
      sources = cmp.config.sources({
        { name = "nvim_lsp" },
        { name = "buffer" },
        { name = "path" },
      })
    })
  end
},
})

-- basic options -------------------------------------------------------------
vim.o.number = true
vim.o.relativenumber = true
vim.o.termguicolors = true
vim.o.expandtab = true
vim.o.shiftwidth = 2
vim.o.tabstop = 2

-- clangd / LSP using native vim.lsp.config (Neovim 0.11+) ---------------------
local clangd_binary_available = vim.fn.executable("clangd") == 1
if not clangd_binary_available then
  vim.notify("clangd not found in PATH — install clangd (apt/brew) for full C/C++ LSP.", vim.log.levels.WARN)
end

-- define clangd config (registers the named config with Neovim)
local capabilities = require("cmp_nvim_lsp").default_capabilities()
vim.lsp.config("clangd", {
  cmd = { "clangd", "--background-index" },
  filetypes = { "c", "cpp", "objc", "objcpp" },
  root_markers = { "compile_commands.json", ".git" },
  -- you can add default on_attach/capabilities here if you want later
})

-- autostart / enable clangd when opening C-family files (safe pcall)
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "c", "cpp", "objc", "objcpp" },
  callback = function()
    if clangd_binary_available then
      local ok, err = pcall(vim.lsp.enable, "clangd")
      if not ok then
        vim.notify("vim.lsp.enable('clangd') failed: " .. tostring(err), vim.log.levels.ERROR)
      end
    end
  end,
})

-- optional: basic keymaps for Git via fugitive ------------------------------
vim.keymap.set("n", "<leader>gs", ":Gstatus<CR>", { noremap = true, silent = true })
vim.keymap.set("n", "<leader>gd", ":Gdiff<CR>", { noremap = true, silent = true })

-- how to open plugin UI / manage plugins -----------------------------------
-- :Lazy        -- opens lazy.nvim UI (updates, install, remove)
-- edit this file: nvim ~/.config/nvim/init.lua

vim.diagnostic.config({
  virtual_text = true,   -- show errors inline
  signs = true,          -- show signs in the gutter
  underline = true,      -- underline the error
  update_in_insert = false,
})

