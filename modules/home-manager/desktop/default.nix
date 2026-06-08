# modules/home-manager/desktop/default.nix
# Desktop environment user configuration

{ config, pkgs, lib, ... }:

{
  imports = [
    ./hyprland.nix
    ./waybar.nix
    ./wofi.nix
    ./dunst.nix
    ./wallpaper.nix
    ./keybinds.nix
  ];

  # Desktop packages
  home.packages = with pkgs; [
    # Screenshot tools
    grim
    slurp
    swappy

    # Utilities
    brightnessctl
    networkmanagerapplet
    pavucontrol

    # App launchers
    nwg-drawer
    fuzzel
  ];

  # GTK icon theme
  gtk = {
    enable = true;
    iconTheme = {
      package = pkgs.papirus-icon-theme;
      name = "Papirus-Dark";
    };
  };
}
