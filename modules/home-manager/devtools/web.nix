# modules/home-manager/devtools/web.nix
# Web development environment (Node.js, TypeScript)

{ config, pkgs, lib, ... }:

{
  options.my.devtools.web = {
    enable = lib.mkEnableOption "Web development environment";
  };

  config = lib.mkIf config.my.devtools.web.enable {
    home.packages = with pkgs; [
      # Node.js
      nodejs_20

      # Package managers
      pnpm
      yarn
      bun

      # TypeScript
      typescript
      # Note: ts-node removed - Node.js 22.6.0+ has built-in TypeScript support

      # Linting/Formatting
      prettier
      eslint

      # Utilities
      miniserve
      simple-http-server
    ];

    # Node.js aliases
    programs.zsh.shellAliases = {
      pn = "pnpm";
      pnx = "pnpm exec";
      pnd = "pnpm dev";
      pnb = "pnpm build";
      pnt = "pnpm test";
    };

    # TypeScript LSP for neovim
    programs.neovim.extraPackages = [
      pkgs.typescript-language-server
    ];

    programs.neovim.extraLuaConfig = lib.mkAfter ''
      -- TypeScript LSP
      require('lspconfig').ts_ls.setup{}
    '';
  };
}
