{
  description = "NixOS configuration with modular structure";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Encrypted secrets management (safe to commit to a public repo)
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, stylix, sops-nix, ... }@inputs:
    let
      system = "x86_64-linux";

      pkgs = import nixpkgs { inherit system; config.allowUnfree = true; };

      # Helper function to create host configurations
      mkHost = import ./lib/mkHost.nix { inherit inputs system; };
    in
    {
      # `nix develop` gives you the tools to manage secrets:
      #   sops secrets/secrets.yaml   # edit encrypted secrets
      #   ssh-to-age                  # derive a host's age key from its SSH key
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [ sops age ssh-to-age mkpasswd ];
        shellHook = ''
          export SOPS_AGE_KEY_FILE="$HOME/.config/sops/age/keys.txt"
          echo "secrets devshell: sops $(sops --version | head -n1)"
        '';
      };

      nixosConfigurations = {
        # Laptop configuration (Hyprland desktop)
        laptop = mkHost {
          hostname = "nixos-laptop";
          username = "sam";
          host = "laptop";
          desktop = true;
        };

        # Server configuration (headless, sops for secrets)
        server = mkHost {
          hostname = "nixos-server";
          username = "sam";
          host = "server";
          sops = true;
        };

        # Main PC (GNOME desktop + gaming)
        main_pc = mkHost {
          hostname = "MainLinux";
          username = "sam";
          host = "main_pc";
          desktop = true;
        };
      };
    };
}
