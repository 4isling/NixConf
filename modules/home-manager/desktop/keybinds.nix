# modules/home-manager/desktop/keybinds.nix
# Additional keybinds and helper scripts

{ config, pkgs, lib, ... }:

{
  home.packages = [
    # Screenshot script
    (pkgs.writeShellScriptBin "screenshot" ''
      SCREENSHOTS_DIR="$HOME/Pictures/Screenshots"
      mkdir -p "$SCREENSHOTS_DIR"
      FILENAME="$SCREENSHOTS_DIR/screenshot_$(date +%Y%m%d_%H%M%S).png"

      case "$1" in
        region)
          ${pkgs.grim}/bin/grim -g "$(${pkgs.slurp}/bin/slurp)" "$FILENAME"
          ;;
        full)
          ${pkgs.grim}/bin/grim "$FILENAME"
          ;;
        annotate)
          ${pkgs.grim}/bin/grim -g "$(${pkgs.slurp}/bin/slurp)" - | ${pkgs.swappy}/bin/swappy -f -
          exit 0
          ;;
        clipboard)
          ${pkgs.grim}/bin/grim -g "$(${pkgs.slurp}/bin/slurp)" - | ${pkgs.wl-clipboard}/bin/wl-copy
          ${pkgs.libnotify}/bin/notify-send "Screenshot" "Copied to clipboard"
          exit 0
          ;;
        *)
          echo "Usage: screenshot [region|full|annotate|clipboard]"
          exit 1
          ;;
      esac

      ${pkgs.wl-clipboard}/bin/wl-copy < "$FILENAME"
      ${pkgs.libnotify}/bin/notify-send "Screenshot Saved" "$FILENAME" -i "$FILENAME"
    '')

    # Keybinds help script
    (pkgs.writeShellScriptBin "keybinds-help" ''
      KEYBINDS=$(cat << 'EOF'
      ╔══════════════════════════════════════════════════════════════╗
      ║                   HYPRLAND KEYBINDINGS                       ║
      ╠══════════════════════════════════════════════════════════════╣
      ║  GENERAL                                                     ║
      ╠══════════════════════════════════════════════════════════════╣
      ║  SUPER + Return      │  Open Terminal (kitty)                ║
      ║  SUPER + Q           │  Close Active Window                  ║
      ║  SUPER + M           │  Exit Hyprland                        ║
      ║  SUPER + R           │  Open App Launcher (wofi)             ║
      ║  SUPER + E           │  Open File Manager                    ║
      ║  SUPER + /           │  Show This Help                       ║
      ╠══════════════════════════════════════════════════════════════╣
      ║  WINDOWS                                                     ║
      ╠══════════════════════════════════════════════════════════════╣
      ║  SUPER + V           │  Toggle Floating Mode                 ║
      ║  SUPER + F           │  Toggle Fullscreen                    ║
      ║  SUPER + P           │  Toggle Pseudo-tiling                 ║
      ║  SUPER + J           │  Toggle Split Direction               ║
      ║  SUPER + Arrow Keys  │  Move Focus                           ║
      ║  SUPER + Mouse Drag  │  Move Window                          ║
      ║  SUPER + Right Click │  Resize Window                        ║
      ╠══════════════════════════════════════════════════════════════╣
      ║  WORKSPACES (French Keyboard)                                ║
      ╠══════════════════════════════════════════════════════════════╣
      ║  SUPER + & é " ' ( - è _ ç  │  Workspace 1-9                 ║
      ║  + SHIFT                    │  Move Window to Workspace      ║
      ╠══════════════════════════════════════════════════════════════╣
      ║  WALLPAPER                                                   ║
      ╠══════════════════════════════════════════════════════════════╣
      ║  SUPER + SHIFT + W   │  Random Wallpaper                     ║
      ║  SUPER + CTRL + W    │  Wallpaper Menu                       ║
      ╠══════════════════════════════════════════════════════════════╣
      ║  SCREENSHOTS                                                 ║
      ╠══════════════════════════════════════════════════════════════╣
      ║  Print               │  Screenshot Region                    ║
      ║  SUPER + Print       │  Screenshot Full Screen               ║
      ║  SUPER + SHIFT + S   │  Screenshot to Clipboard              ║
      ║  SUPER + CTRL + S    │  Screenshot + Annotate                ║
      ╠══════════════════════════════════════════════════════════════╣
      ║  APPS                                                        ║
      ╠══════════════════════════════════════════════════════════════╣
      ║  SUPER + B           │  Browser (Brave)                      ║
      ║  SUPER + C           │  Code Editor (Zed)                    ║
      ║  SUPER + A           │  App Drawer                           ║
      ║  SUPER + L           │  Lock Screen                          ║
      ╚══════════════════════════════════════════════════════════════╝
      EOF
      )

      echo "$KEYBINDS" | ${pkgs.wofi}/bin/wofi --dmenu --prompt "Keybindings" \
        --width 700 --height 600 --cache-file /dev/null
    '')
  ];

  # Additional keybinds for hyprland
  wayland.windowManager.hyprland.settings.bind = [
    # Help
    "$mod, slash, exec, keybinds-help"

    # Apps
    "$mod, B, exec, brave"
    "$mod, C, exec, zeditor"
    "$mod, A, exec, nwg-drawer"

    # Screenshots
    ", Print, exec, screenshot region"
    "$mod, Print, exec, screenshot full"
    "$mod SHIFT, S, exec, screenshot clipboard"
    "$mod CTRL, S, exec, screenshot annotate"
  ];
}
