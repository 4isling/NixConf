# modules/nixos/desktop/fonts.nix
# System fonts configuration

{ config, pkgs, lib, ... }:

{
  fonts = {
    packages = with pkgs; [
      # Nerd fonts (icons + programming)
      nerd-fonts.jetbrains-mono
      nerd-fonts.fira-code

      # Noto fonts (wide language support)
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji

      # UI font
      inter
    ];

    fontconfig = {
      enable = true;
      defaultFonts = {
        monospace = [ "JetBrainsMono Nerd Font" ];
        sansSerif = [ "Inter" "Noto Sans" ];
        serif = [ "Noto Serif" ];
        emoji = [ "Noto Color Emoji" ];
      };
    };
  };
}
