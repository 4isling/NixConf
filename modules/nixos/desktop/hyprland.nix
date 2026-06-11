# modules/nixos/desktop/hyprland.nix
# Hyprland compositor and display manager

{ config, pkgs, lib, ... }:

{
  # Hyprland compositor
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  # X server for XWayland
  services.xserver = {
    enable = true;
    xkb = {
      layout = "fr";
      variant = "";
    };
  };

  # Display manager (greetd with tuigreet)
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --asterisks --cmd Hyprland";
        user = "greeter";
      };
    };
  };

  # Swaylock PAM integration
  security.pam.services.swaylock = {};

  # Wayland essentials
  environment.systemPackages = with pkgs; [
    wl-clipboard
    wev
    wlr-randr
  ];

  # Hyprland utilities
  environment.systemPackages = with pkgs; [
    waybar
    wofi
    dunst
    grim
    slurp
    swaylock-effects
    swayidle
    hyprpaper
    networkmanagerapplet
    brightnessctl
    pamixer
  ];
}
