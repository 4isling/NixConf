# modules/nixos/desktop/kde.nix
# KDE Plasma 6 desktop environment

{ config, pkgs, lib, ... }:

{
  # KDE Plasma
  services.desktopManager.plasma6.enable = true;
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };

  # X server for XWayland
  services.xserver = {
    enable = true;
    xkb = {
      layout = "fr";
      variant = "";
    };
  };

  # KDE-specific packages
  environment.systemPackages = with pkgs; [
    kdePackages.kate
    kdePackages.kcalc
    kdePackages.filelight
    kdePackages.yakuake
  ];
}
