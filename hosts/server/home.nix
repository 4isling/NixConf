# hosts/server/home.nix
# Minimal server home configuration

{ config, pkgs, lib, inputs, username, ... }:

{
  imports = [
    # Shell only (no desktop)
    ../../modules/home-manager/shell
  ];

  # Home Manager basics
  home = {
    username = username;
    homeDirectory = "/home/${username}";
    stateVersion = "23.11";
  };

  programs.home-manager.enable = true;

  # Basic git config for server
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Sam";
        email = "sam.rogeron@gmail.com";
      };
      init.defaultBranch = "main";
    };
  };

  # Server-specific packages
  home.packages = with pkgs; [
    # Editors
    vim

    # Monitoring
    htop
    btop
  ];
}
