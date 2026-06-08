# modules/nixos/server/containers.nix
# Podman container runtime

{ config, pkgs, lib, ... }:

{
  # Podman (rootless containers)
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;  # Allow using `docker` command
    defaultNetwork.settings.dns_enabled = true;
    autoPrune = {
      enable = true;
      dates = "weekly";
    };
  };

  virtualisation.oci-containers.backend = "podman";

  # Container management tools
  environment.systemPackages = with pkgs; [
    podman-compose
    podman-tui
  ];
}
