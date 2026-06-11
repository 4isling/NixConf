# lib/mkHost.nix
# Helper function to create NixOS host configurations
# This reduces duplication and makes adding new hosts easy
#
# Usage:
#   mkHost {
#     hostname = "nixos-laptop";
#     username = "sam";
#     host = "laptop";       # maps to hosts/laptop/
#     desktop = true;
#   };

{ inputs, system }:

{ hostname
, username
, host          # Name of the directory under hosts/
, desktop ? false
}:

let
  hostPath = ../hosts + "/${host}";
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
    hostPath

    # Home Manager integration
    inputs.home-manager.nixosModules.home-manager
    {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "backup";
        extraSpecialArgs = { inherit inputs username desktop; };
        users.${username} = import (hostPath + "/home.nix");
      };
    }

    # Set hostname
    { networking.hostName = hostname; }
  ];
}
