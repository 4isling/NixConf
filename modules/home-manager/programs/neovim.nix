# modules/home-manager/programs/neovim.nix
# Neovim configuration

{ config, pkgs, lib, ... }:

{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;

    extraPackages = with pkgs; [
      # Language servers
      lua-language-server
      nil  # Nix LSP
      nodePackages.typescript-language-server
      python311Packages.python-lsp-server

      # Formatters
      nodePackages.prettier
      stylua
      black

      # Tools for telescope
      ripgrep
      fd
      tree-sitter
    ];

    plugins = with pkgs.vimPlugins; [
      {
        plugin = lazy-nvim;
        type = "lua";
        config = ''
          require("lazy").setup({
            -- Theme (Stylix will configure)
            { "catppuccin/nvim", name = "catppuccin" },

            -- UI
            "nvim-tree/nvim-web-devicons",
            "nvim-lualine/lualine.nvim",
            "akinsho/bufferline.nvim",
            "lukas-reineke/indent-blankline.nvim",
            "folke/trouble.nvim",

            -- Navigation
            {
              "nvim-telescope/telescope.nvim",
              dependencies = { "nvim-lua/plenary.nvim" }
            },
            "nvim-telescope/telescope-file-browser.nvim",

            -- Treesitter
            {
              "nvim-treesitter/nvim-treesitter",
              build = ":TSUpdate",
            },
            "nvim-treesitter/nvim-treesitter-context",

            -- LSP
            "neovim/nvim-lspconfig",
            "hrsh7th/nvim-cmp",
            "hrsh7th/cmp-nvim-lsp",
            "hrsh7th/cmp-buffer",
            "hrsh7th/cmp-path",
            "L3MON4D3/LuaSnip",
            "saadparwaiz1/cmp_luasnip",
            "rafamadriz/friendly-snippets",
            "folke/neodev.nvim",

            -- Git
            "lewis6991/gitsigns.nvim",
            "tpope/vim-fugitive",

            -- Utilities
            "windwp/nvim-autopairs",
            "numToStr/Comment.nvim",
            "folke/which-key.nvim",
            "stevearc/oil.nvim",

            -- Terminal
            "akinsho/toggleterm.nvim",
          })
        '';
      }
    ];

    extraLuaConfig = ''
      -- Leader key
      vim.g.mapleader = " "
      vim.g.maplocalleader = " "

      -- UI
      vim.opt.number = true
      vim.opt.relativenumber = true
      vim.opt.signcolumn = "yes"
      vim.opt.cursorline = true
      vim.opt.termguicolors = true
      vim.opt.showmode = false
      vim.opt.colorcolumn = "80"

      -- Editing
      vim.opt.expandtab = true
      vim.opt.shiftwidth = 2
      vim.opt.tabstop = 2
      vim.opt.smartindent = true
      vim.opt.wrap = false
      vim.opt.scrolloff = 8
      vim.opt.sidescrolloff = 8

      -- Search
      vim.opt.ignorecase = true
      vim.opt.smartcase = true
      vim.opt.hlsearch = true
      vim.opt.incsearch = true

      -- Theme
      vim.cmd.colorscheme "catppuccin"

      -- LSP
      local lspconfig = require('lspconfig')
      lspconfig.nil_ls.setup{}
      lspconfig.pylsp.setup{}
      lspconfig.lua_ls.setup{}

      -- LSP keymaps
      vim.keymap.set('n', 'gD', vim.lsp.buf.declaration)
      vim.keymap.set('n', 'gd', vim.lsp.buf.definition)
      vim.keymap.set('n', 'K', vim.lsp.buf.hover)
      vim.keymap.set('n', 'gi', vim.lsp.buf.implementation)
      vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help)
      vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename)
      vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action)

      -- Telescope
      local telescope = require('telescope')
      telescope.setup{}
      local builtin = require('telescope.builtin')
      vim.keymap.set('n', '<leader>ff', builtin.find_files)
      vim.keymap.set('n', '<leader>fg', builtin.live_grep)
      vim.keymap.set('n', '<leader>fb', builtin.buffers)
      vim.keymap.set('n', '<leader>fh', builtin.help_tags)

      -- Treesitter
      require('nvim-treesitter.configs').setup {
        highlight = { enable = true },
        indent = { enable = true },
      }

      -- Terminal
      require('toggleterm').setup{
        open_mapping = [[<C-\>]],
        direction = 'float',
      }

      -- Plugins setup
      require('gitsigns').setup()
      require('nvim-autopairs').setup()
      require('Comment').setup()
      require('which-key').setup()
      require('oil').setup()
      require('lualine').setup()
      require('bufferline').setup{}
    '';
  };
}
