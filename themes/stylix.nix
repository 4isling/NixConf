# themes/stylix.nix
# Stylix configuration for automatic theming from wallpaper

{ config, pkgs, lib, ... }:

{
  stylix = {
    enable = true;

    # Auto-generate colors from wallpaper
    # Note: Use an actual file, not a symlink (symlinks don't work in Nix store)
    # Change this to your preferred wallpaper
    image = ../wallpapers/wallpaper_1.jpg;

    # Dark theme
    polarity = "dark";

    # Force a specific base16 scheme (overrides wallpaper auto-generation).
    # gruvbox-dark-hard = darkest variant (bg #1d2021). Swap "hard" -> "medium"/"soft" to lighten.
    base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-dark-hard.yaml";

    # Font configuration
    fonts = {
      monospace = {
        package = pkgs.nerd-fonts.jetbrains-mono;
        name = "JetBrainsMono Nerd Font";
      };
      sansSerif = {
        package = pkgs.inter;
        name = "Inter";
      };
      serif = {
        package = pkgs.noto-fonts;
        name = "Noto Serif";
      };
      emoji = {
        package = pkgs.noto-fonts-color-emoji;
        name = "Noto Color Emoji";
      };

      sizes = {
        terminal = 12;
        applications = 11;
        desktop = 11;
        popups = 11;
      };
    };

    # Cursor theme
    cursor = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 24;
    };

    # Opacity settings
    opacity = {
      terminal = 0.95;
      applications = 1.0;
      desktop = 1.0;
      popups = 0.95;
    };

    # Target-specific settings
    targets = {
      # Greetd/tuigreet
      grub.enable = false;  # We use systemd-boot

      # Console
      console.enable = true;

      # GTK
      gtk.enable = true;
    };
  };

}
