# lib/mkHost.nix
# Helper function to create NixOS host configurations
# This reduces duplication and makes adding new hosts easy

{ inputs, system }:

{ hostname
, username
, desktop ? false  # Enable desktop environment
}:

let
  pkgs = import inputs.nixpkgs {
    inherit system;
    config.allowUnfree = true;
  };
in
inputs.nixpkgs.lib.nixosSystem {
  inherit system;

  specialArgs = {
    inherit inputs username desktop;
  };

  modules = [
    # Encrypted secrets (sops-nix). The host decrypts on boot using its
    # SSH host key; see ../modules/nixos/secrets for the wiring.
    inputs.sops-nix.nixosModules.sops
    ../modules/nixos/secrets

    # Stylix theming (system-wide)
    inputs.stylix.nixosModules.stylix
    ../themes/stylix.nix

    # Common modules (shared by all hosts)
    ../hosts/common

    # Host-specific configuration
    (if desktop
      then ../hosts/laptop
      else ../hosts/server)

    # Home Manager integration
    inputs.home-manager.nixosModules.home-manager
    {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "backup";
        extraSpecialArgs = { inherit inputs username desktop; };
        users.${username} = import (
          if desktop
            then ../hosts/laptop/home.nix
            else ../hosts/server/home.nix
        );
      };
    }

    # Set hostname
    { networking.hostName = hostname; }
  ];
}
