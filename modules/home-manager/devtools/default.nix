# modules/home-manager/devtools/default.nix
# Development tools with toggleable options

{ config, pkgs, lib, ... }:

{
  imports = [
    ./rust.nix
    ./python.nix
    ./java.nix
    ./web.nix
    ./claude.nix
  ];

  # Define the options namespace
  options.my.devtools = {
    # Each devtool module defines its own enable option
  };

  # Common dev tools (always available)
  config = {
    home.packages = with pkgs; [
      # Database tools
      dbeaver-bin
    ];
  };
}
