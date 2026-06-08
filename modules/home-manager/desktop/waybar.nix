# modules/home-manager/desktop/waybar.nix
# Waybar configuration (colors handled by Stylix)

{ config, pkgs, lib, ... }:

{
  programs.waybar = {
    enable = true;
    systemd.enable = true;

    settings = {
      mainBar = {
        layer = "top";
        position = "top";
        height = 32;
        spacing = 4;

        modules-left = [ "hyprland/workspaces" "hyprland/window" ];
        modules-center = [ "clock" ];
        modules-right = [ "backlight" "pulseaudio" "network" "cpu" "memory" "battery" "tray" ];

        "hyprland/workspaces" = {
          disable-scroll = false;
          all-outputs = true;
        };

        clock = {
          timezone = "Europe/Paris";
          format = "{:%H:%M}";
          format-alt = "{:%A %d %B %Y}";
          tooltip-format = "<tt>{calendar}</tt>";
        };

	backlight = {
	  device = "auto";
	  format = "{icon} {percent}%";
	  format-icons = [ "󰃞" "󰃟" "󰃠" ];
	  on-scroll-up = "brightnessctl set +5%";
	  on-scroll-down = "brightnessctl set 5%-";
  	  tooltip = false;
	};

        cpu = {
          format = "󰻠 {usage}%";
          interval = 2;
        };

        memory = {
          format = "󰍛 {percentage}%";
          interval = 2;
        };

        battery = {
          format = "{icon} {capacity}%";
          format-charging = "󰂄 {capacity}%";
          format-plugged = "󰂄 {capacity}%";
          format-icons = [ "󰂎" "󰁺" "󰁻" "󰁼" "󰁽" "󰁾" "󰁿" "󰂀" "󰂁" "󰂂" "󰁹" ];
          states = {
            warning = 30;
            critical = 15;
          };
        };

        network = {
          format-wifi = "󰖩 {signalStrength}%";
          format-ethernet = "󰈀 {ipaddr}";
          format-disconnected = "󰖪";
          tooltip-format = "{ifname}: {ipaddr}";
        };

        pulseaudio = {
          format = "{icon} {volume}%";
          format-muted = "󰝟";
          format-icons = {
            default = [ "󰕿" "󰖀" "󰕾" ];
          };
          on-click = "pavucontrol";
	  on-click-right = "pamixer -t";
	  on-scroll-up = "pamixer -i 5";
	  on-scroll-down = "pamixer -d 5";
        };

        tray = {
          spacing = 10;
        };
      };
    };

    # Minimal style - Stylix will override colors
    style = ''
      * {
        font-family: "JetBrainsMono Nerd Font";
        font-size: 13px;
        min-height: 0;
      }

      window#waybar {
        background: transparent;
      }

      window#waybar > box {
        border-radius: 10px;
        margin: 5px 10px;
        padding: 2px 10px;
      }

      #workspaces button {
        padding: 0 8px;
        border-radius: 6px;
        margin: 2px;
      }

      #clock, #cpu, #memory, #battery, #network, #pulseaudio, #tray {
        padding: 0 10px;
        margin: 2px 0;
      }
    '';
  };
}
