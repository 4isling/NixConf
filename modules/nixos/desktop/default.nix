# modules/nixos/desktop/default.nix
# Desktop environment meta-module
{ config, pkgs, lib, ... }:
{
  imports = [
    ./hyprland.nix
    ./audio.nix
    ./fonts.nix
  ];

  # XDG portal for desktop integration
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config.common.default = "*";
  };

  # Graphics
  hardware.graphics.enable = true;

  # Run dynamically linked binaries
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc
      openssl
      xorg.libX11
      xorg.libXcursor
      xorg.libXrandr
      xorg.libXi
      xorg.libxcb
      libxkbcommon
      vulkan-loader
      libGL
      alsa-lib
      udev
      wayland
   ];
  };

  # Security for desktop
  security = {
    rtkit.enable = true;
    pam.services.swaylock = {};
  };

  # Desktop utilities
  environment.systemPackages = with pkgs; [
    # Wayland essentials
    wl-clipboard
    wev
    wlr-randr
    # Qt Wayland support
    qt5.qtwayland
    qt6.qtwayland
    # Notifications
    libnotify
    # File manager
    nautilus
    # Polkit agent
    polkit_gnome
  ];

  # Enable dconf for GTK apps
  programs.dconf.enable = true;
}
