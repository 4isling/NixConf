# modules/home-manager/shell/default.nix
# Shell configuration module

{ config, pkgs, lib, ... }:

{
  imports = [
    ./zsh.nix
    ./starship.nix
  ];

  # Shell utilities
  home.packages = with pkgs; [
    eza       # Modern ls
    bat       # Modern cat
    ripgrep   # Modern grep
    fd        # Modern find
    btop      # Modern top
    zoxide    # Smart cd
    fzf       # Fuzzy finder
  ];

  # Session path
  home.sessionPath = [
    "$HOME/.local/bin"
  ];
}
