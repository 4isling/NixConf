# hosts/laptop/default.nix
# Laptop-specific NixOS configuration

{ config, pkgs, lib, inputs, username, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/desktop
    ../../modules/nixos/desktop/hyprland.nix
  ];

  # Laptop-specific user groups
  users.users.${username}.extraGroups = [ "video" "docker" "postgres" "mysql" ];

  # Docker
  virtualisation.docker = {
    enable = true;
    enableOnBoot = true;
  };

  # Database services (for development)
  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_14;
  };

  services.mysql = {
    enable = true;
    package = pkgs.mysql80;
  };

  # Laptop power management
  services.thermald.enable = true;
  services.tlp.enable = true;

  # Printing
  services.printing.enable = true;

  # Bluetooth
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  # Laptop-specific packages
  environment.systemPackages = with pkgs; [
    # Development languages
    python3
    nodejs
    go
  ];
}
