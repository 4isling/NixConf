# modules/home-manager/programs/kitty.nix
# Kitty terminal configuration (colors handled by Stylix)

{ config, pkgs, lib, ... }:

{
  programs.kitty = {
    enable = true;

    settings = {
      # Window
      window_padding_width = 8;
      enable_audio_bell = false;
      confirm_os_window_close = 0;
      scrollback_lines = 10000;

      # Font size (Stylix sets the font family)
      font_size = 12;

      # Note: background_opacity is set by Stylix

      # Cursor
      cursor_shape = "beam";
      cursor_blink_interval = 0;

      # URLs
      url_style = "curly";
      detect_urls = true;

      # Tab bar
      tab_bar_edge = "bottom";
      tab_bar_style = "powerline";
      tab_powerline_style = "slanted";
    };

    keybindings = {
      "ctrl+shift+t" = "new_tab";
      "ctrl+shift+w" = "close_tab";
      "ctrl+shift+left" = "previous_tab";
      "ctrl+shift+right" = "next_tab";
      "ctrl+shift+c" = "copy_to_clipboard";
      "ctrl+shift+v" = "paste_from_clipboard";
      "ctrl+plus" = "change_font_size all +1.0";
      "ctrl+minus" = "change_font_size all -1.0";
      "ctrl+0" = "change_font_size all 0";
    };
  };
}
