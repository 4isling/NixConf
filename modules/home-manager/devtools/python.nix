# modules/home-manager/devtools/python.nix
# Python development environment

{ config, pkgs, lib, ... }:

{
  options.my.devtools.python = {
    enable = lib.mkEnableOption "Python development environment";
  };

  config = lib.mkIf config.my.devtools.python.enable {
    home.packages = with pkgs; [
      # Python interpreter
      python3

      # Package management
      poetry
      pipx

      # Linting and formatting
      black
      ruff
      mypy

      # Development tools
      python311Packages.ipython
      python311Packages.pytest
      python311Packages.debugpy
    ];

    # Python aliases
    programs.zsh.shellAliases = {
      py = "python3";
      ipy = "ipython";
      poe = "poetry";
      pytest = "python -m pytest";
    };

    # Python LSP for neovim (already included in base neovim config)
    programs.neovim.extraLuaConfig = lib.mkAfter ''
      -- Python LSP configuration
      require('lspconfig').pylsp.setup{
        settings = {
          pylsp = {
            plugins = {
              pycodestyle = { enabled = false },
              mccabe = { enabled = false },
              pyflakes = { enabled = false },
              ruff = { enabled = true },
            }
          }
        }
      }
    '';
  };
}
