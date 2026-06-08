# modules/nixos/server/default.nix
# Server modules

{ config, pkgs, lib, ... }:

{
  imports = [
    ./containers.nix
    ./services.nix
  ];

  # No X server
  services.xserver.enable = false;

  # Thermal management
  services.thermald.enable = true;
}
