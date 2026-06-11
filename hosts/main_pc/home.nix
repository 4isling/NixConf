# hosts/main_pc/home.nix
# Main PC user configuration

{ config, pkgs, lib, inputs, username, ... }:

{
  imports = [
    # Shell
    ../../modules/home-manager/shell

    # Desktop environment
    ../../modules/home-manager/desktop

    # Programs
    ../../modules/home-manager/programs

    # Development tools
    ../../modules/home-manager/devtools
  ];

  # ============================================
  # Home Manager basics
  # ============================================
  home = {
    username = username;
    homeDirectory = "/home/${username}";
    stateVersion = "25.05";
  };

  programs.home-manager.enable = true;

  # ============================================
  # Development tools toggles
  # ============================================
  my.devtools = {
    rust = {
      enable = true;
      includeZed = true;
      includeBevy = true;
    };

    python.enable = true;

    java = {
      enable = true;
      includeAndroidStudio = true;
    };

    web.enable = true;
  };

  # ============================================
  # Additional packages (main PC specific)
  # ============================================
  home.packages = with pkgs; [
    vscode
    kitty
    alacritty
    firefox
    localsend
    discord-rpc
    neofetch
  ];
}
