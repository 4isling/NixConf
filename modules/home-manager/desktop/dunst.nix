# modules/home-manager/desktop/dunst.nix
# Dunst notification daemon (colors handled by Stylix)

{ config, pkgs, lib, ... }:

{
  services.dunst = {
    enable = true;

    settings = {
      global = {
        follow = "mouse";
        width = 300;
        height = 100;
        origin = "top-right";
        offset = "10x50";
        corner_radius = 10;
        # Note: font is set by Stylix

        # Behavior
        indicate_hidden = true;
        shrink = false;
        separator_height = 2;
        padding = 8;
        horizontal_padding = 10;
        frame_width = 2;
        sort = true;

        # Progress bar
        progress_bar = true;
        progress_bar_height = 10;
        progress_bar_frame_width = 1;
        progress_bar_min_width = 150;
        progress_bar_max_width = 300;

        # Text
        line_height = 0;
        markup = "full";
        format = "<b>%s</b>\\n%b";
        alignment = "left";
        vertical_alignment = "center";
        show_age_threshold = 60;
        word_wrap = true;
        ellipsize = "middle";
        ignore_newline = false;
        stack_duplicates = true;
        hide_duplicate_count = false;
        show_indicators = true;

        # Icons
        icon_position = "left";
        min_icon_size = 0;
        max_icon_size = 32;

        # Mouse
        mouse_left_click = "close_current";
        mouse_middle_click = "do_action, close_current";
        mouse_right_click = "close_all";
      };

      urgency_low = {
        timeout = 5;
      };

      urgency_normal = {
        timeout = 10;
      };

      urgency_critical = {
        timeout = 0;
      };
    };
  };
}
