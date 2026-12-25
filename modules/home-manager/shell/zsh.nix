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

      # NixOS — source of truth is the git repo at ~/nixos (not /etc/nixos)
      rebuild = "sudo nixos-rebuild switch --flake $HOME/nixos#laptop";
      rebuild-server = "sudo nixos-rebuild switch --flake $HOME/nixos#server";
      update = "nix flake update --flake $HOME/nixos";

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

      # ESP32 Xtensa toolchain (written by `espup install`). Only sourced if
      # present, so shells stay clean on hosts where it isn't installed.
      [ -f "$HOME/export-esp.sh" ] && source "$HOME/export-esp.sh"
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
