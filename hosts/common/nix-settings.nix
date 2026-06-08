# hosts/common/nix-settings.nix
# Nix daemon and store configuration

{ config, pkgs, lib, username, ... }:

{
  nix = {
    settings = {
      # Enable flakes and new nix command
      experimental-features = [ "nix-command" "flakes" ];

      # Users allowed to use nix
      trusted-users = [ "root" username ];

      # Optimize store automatically
      auto-optimise-store = true;

      # Reduce build noise
      warn-dirty = false;
    };

    # Garbage collection
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
}
