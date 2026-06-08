# modules/home-manager/shell/zsh.nix
# Zsh configuration

{ config, pkgs, lib, ... }:

{
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases = {
      # File listing
      ls = "eza --icons";
      ll = "eza -la --icons";
      la = "eza -a --icons";
      lt = "eza --tree --icons";

      # Modern replacements
      cat = "bat";
      cd = "z";

      # NixOS
      rebuild = "sudo nixos-rebuild switch --flake /etc/nixos#laptop";
      rebuild-server = "sudo nixos-rebuild switch --flake /etc/nixos#server";
      update = "nix flake update /etc/nixos";

      # Git
      g = "git";
      gs = "git status";
      ga = "git add";
      gc = "git commit";
      gp = "git push";
      gl = "git pull";
      gd = "git diff";
      lg = "lazygit";
    };

    initContent = ''
      # Initialize zoxide
      eval "$(zoxide init zsh)"

      # Better history search
      bindkey '^[[A' history-search-backward
      bindkey '^[[B' history-search-forward
    '';

    oh-my-zsh = {
      enable = true;
      plugins = [ "git" "docker" "sudo" ];
    };

    history = {
      size = 10000;
      save = 10000;
      ignoreDups = true;
      ignoreAllDups = true;
      ignoreSpace = true;
    };
  };
}
