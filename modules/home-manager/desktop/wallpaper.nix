# modules/home-manager/desktop/wallpaper.nix
# Wallpaper management with hyprpaper

{ config, pkgs, lib, ... }:

{
  home.packages = [
    pkgs.hyprpaper

    # Wallpaper switcher script
    (pkgs.writeShellScriptBin "wallpaper-switcher" ''
      WALLPAPER_DIR="/etc/nixos/wallpapers"
      CURRENT_LINK="$WALLPAPER_DIR/current.png"

      if [ -n "$1" ] && [ -f "$WALLPAPER_DIR/$1" ]; then
        WALLPAPER="$WALLPAPER_DIR/$1"
      else
        WALLPAPER=$(find "$WALLPAPER_DIR" -type f \( -name "*.jpg" -o -name "*.png" \) ! -name "current.png" | shuf -n 1)
      fi

      [ -z "$WALLPAPER" ] && echo "No wallpapers found" && exit 1

      sudo ln -sf "$WALLPAPER" "$CURRENT_LINK"
      killall hyprpaper 2>/dev/null
      hyprpaper &
      ${pkgs.libnotify}/bin/notify-send "Wallpaper Changed" "$(basename "$WALLPAPER")"
    '')

    # Wallpaper menu script
    (pkgs.writeShellScriptBin "wallpaper-menu" ''
      WALLPAPER_DIR="/etc/nixos/wallpapers"
      selected=$(find "$WALLPAPER_DIR" -type f \( -name "*.jpg" -o -name "*.png" \) ! -name "current.png" -printf "%f\n" | sort | ${pkgs.wofi}/bin/wofi --dmenu --prompt "Select wallpaper")
      [ -n "$selected" ] && wallpaper-switcher "$selected"
    '')
  ];

  # Hyprpaper config
  xdg.configFile."hypr/hyprpaper.conf".text = ''
    preload = /etc/nixos/wallpapers/current.png
    wallpaper = ,/etc/nixos/wallpapers/current.png
    ipc = off
    splash = false
  '';

  # Add wallpaper keybinds to hyprland
  wayland.windowManager.hyprland.settings.bind = [
    "$mod SHIFT, W, exec, wallpaper-switcher"
    "$mod CTRL, W, exec, wallpaper-menu"
  ];
}
