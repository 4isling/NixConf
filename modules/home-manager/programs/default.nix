# modules/home-manager/programs/default.nix
# Common programs configuration

{ config, pkgs, lib, ... }:

{
  imports = [
    ./kitty.nix
    ./git.nix
    ./neovim.nix
  ];

  # Common packages
  home.packages = with pkgs; [
    brave
    keepassxc
    jocalsend
  ];
}
