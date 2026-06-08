# modules/home-manager/desktop/wofi.nix
# Wofi launcher configuration (colors handled by Stylix)

{ config, pkgs, lib, ... }:

{
  programs.wofi = {
    enable = true;

    settings = {
      show = "drun";
      width = 600;
      height = 400;
      always_parse_args = true;
      show_all = false;
      print_command = true;
      layer = "overlay";
      insensitive = true;
      prompt = "Search...";
      image_size = 24;
      columns = 1;
    };

    # Minimal style - Stylix will add colors
    style = ''
      * {
        font-family: "JetBrainsMono Nerd Font";
        font-size: 14px;
      }

      window {
        border-radius: 10px;
        border: 2px solid;
      }

      #input {
        border-radius: 8px;
        padding: 8px;
        margin: 8px;
      }

      #inner-box {
        margin: 8px;
      }

      #entry {
        padding: 8px;
        border-radius: 6px;
      }
    '';
  };
}
