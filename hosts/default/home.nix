# hosts/default/home.nix
{ config, pkgs, lib, inputs, ... }:
{
  imports = [
    ../../modules/home-manager/neovim.nix
    ../../modules/home-manager/wallpaper.nix
    ../../modules/home-manager/rust-dev.nix
    ../../modules/home-manager/keybinds-helper.nix
  ];

  home = {
    username = "sam";
    homeDirectory = "/home/sam";
    stateVersion = "23.11";

    packages = with pkgs; [
      brave
      keepassxc
      eza bat ripgrep fd btop zoxide fzf
      python3 poetry
      nodejs jdk17
      dbeaver-bin postgresql mysql80
      git gh lazygit
      pavucontrol
      grim slurp wl-clipboard networkmanagerapplet brightnessctl
    ];

    sessionPath = [
      "$HOME/.cargo/bin"
      "$HOME/.local/bin"
    ];
  };

  programs = {
    home-manager.enable = true;

    kitty = {
      enable = true;
      settings = {
        # Catppuccin Mocha theme colors
        background = "#1e1e2e";
        foreground = "#cdd6f4";
        cursor = "#f5e0dc";
        selection_background = "#45475a";

        # Window
        window_padding_width = 8;
        enable_audio_bell = false;
        confirm_os_window_close = 0;
        scrollback_lines = 10000;

        # Font
        font_family = "JetBrainsMono Nerd Font";
        font_size = 12;

        # Opacity
        background_opacity = "0.95";
      };
    };

    wofi = {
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
      };
      style = ''
        * {
          font-family: "JetBrainsMono Nerd Font";
          font-size: 14px;
        }
        window {
          background-color: #1e1e2e;
          border-radius: 10px;
          border: 2px solid #cba6f7;
        }
        #input {
          background-color: #313244;
          color: #cdd6f4;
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
          color: #cdd6f4;
        }
        #entry:selected {
          background-color: #45475a;
        }
      '';
    };

    waybar = {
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
          modules-right = [ "pulseaudio" "network" "cpu" "memory" "battery" "tray" ];

          "hyprland/workspaces".disable-scroll = false;

          clock = {
            timezone = "Europe/Paris";
            format = "{:%H:%M}";
            format-alt = "{:%A %d %B %Y}";
          };

          cpu.format = "󰻠 {usage}%";
          memory.format = "󰍛 {percentage}%";

          battery = {
            format = "{icon} {capacity}%";
            format-charging = "󰂄 {capacity}%";
            format-icons = [ "󰂎" "󰁺" "󰁻" "󰁼" "󰁽" "󰁾" "󰁿" "󰂀" "󰂁" "󰂂" "󰁹" ];
          };

          network = {
            format-wifi = "󰖩 {signalStrength}%";
            format-disconnected = "󰖪";
          };

          pulseaudio = {
            format = "{icon} {volume}%";
            format-muted = "󰝟";
            format-icons.default = [ "󰕿" "󰖀" "󰕾" ];
            on-click = "pavucontrol";
          };

          tray.spacing = 10;
        };
      };
      style = ''
        * {
          font-family: "JetBrainsMono Nerd Font";
          font-size: 13px;
          min-height: 0;
        }

        #workspaces button {
          color: #cdd6f4;
          padding: 0 8px;
          border-radius: 6px;
          margin: 2px;
        }

        #workspaces button.active {
          background: #cba6f7;
          color: #1e1e2e;
        }

        #clock, #cpu, #memory, #battery, #network, #pulseaudio, #tray {
          color: #cdd6f4;
          padding: 0 10px;
          margin: 2px 0;
        }

        #battery.critical:not(.charging) {
          background: #f38ba8;
          color: #1e1e2e;
        }
      '';
    };

    git = {
      enable = true;
      settings = {
	user.name = "Sam";
	user.email = "sam.rogeron@gmail.com";
        init.defaultBranch = "main";
        pull.rebase = false;
        push.autoSetupRemote = true;
      };
    };

    zsh = {
      enable = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      shellAliases = {
        ls = "eza --icons";
        ll = "eza -la --icons";
        cat = "bat";
        cd = "z";
        rebuild = "sudo nixos-rebuild switch --flake /etc/nixos#nixossam";
        update = "nix flake update /etc/nixos";
        g = "git";
        gs = "git status";
        lg = "lazygit";
      };

      initContent = ''
        eval "$(zoxide init zsh)"
      '';

      oh-my-zsh = {
        enable = true;
        plugins = [ "git" "docker" ];
      };
    };

    starship = {
      enable = true;
      settings.add_newline = false;
    };

    neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
    };
  };

  # Hyprland - with manual Catppuccin colors
  wayland.windowManager.hyprland = {
    enable = true;
    systemd.enable = true;
    xwayland.enable = true;

    settings = {
      "$mod" = "SUPER";

      input = {
        kb_layout = "fr";
        follow_mouse = 1;
        touchpad.natural_scroll = true;
      };

      monitor = [ ",preferred,auto,1" ];

      exec-once = [
        "waybar"
        "dunst"
        "nm-applet --indicator"
        "hyprpaper"
      ];

      general = {
        gaps_in = 5;
        gaps_out = 10;
        border_size = 2;
        # Catppuccin Mocha colors
        "col.active_border" = "rgb(cba6f7)";   # Mauve
        "col.inactive_border" = "rgb(313244)"; # Surface0
        layout = "dwindle";
        resize_on_border = true;
      };

      dwindle = {
        pseudotile = true;
        preserve_split = true;
      };

      decoration = {
        rounding = 10;
        blur = {
          enabled = true;
          size = 5;
          passes = 2;
        };
      };

      animations = {
        enabled = true;
        bezier = "myBezier, 0.05, 0.9, 0.1, 1.05";
        animation = [
          "windows, 1, 5, myBezier"
          "windowsOut, 1, 5, default, popin 80%"
          "fade, 1, 5, default"
          "workspaces, 1, 4, default"
        ];
      };

      misc = {
        disable_hyprland_logo = true;
        disable_splash_rendering = true;
      };

      bind = [
        "$mod, Return, exec, kitty"
        "$mod, Q, killactive,"
        "$mod, M, exit,"
        "$mod, E, exec, nautilus"
        "$mod, V, togglefloating,"
        "$mod, R, exec, wofi --show drun"
        "$mod, F, fullscreen, 1"

        "$mod, left, movefocus, l"
        "$mod, right, movefocus, r"
        "$mod, up, movefocus, u"
        "$mod, down, movefocus, d"

        "$mod, ampersand, workspace, 1"
        "$mod, eacute, workspace, 2"
        "$mod, quotedbl, workspace, 3"
        "$mod, apostrophe, workspace, 4"
        "$mod, parenleft, workspace, 5"
        "$mod, minus, workspace, 6"
        "$mod, egrave, workspace, 7"
        "$mod, underscore, workspace, 8"
        "$mod, ccedilla, workspace, 9"

        "$mod SHIFT, ampersand, movetoworkspace, 1"
        "$mod SHIFT, eacute, movetoworkspace, 2"
        "$mod SHIFT, quotedbl, movetoworkspace, 3"
        "$mod SHIFT, apostrophe, movetoworkspace, 4"
        "$mod SHIFT, parenleft, movetoworkspace, 5"
        "$mod SHIFT, minus, movetoworkspace, 6"
        "$mod SHIFT, egrave, movetoworkspace, 7"
        "$mod SHIFT, underscore, movetoworkspace, 8"
        "$mod SHIFT, ccedilla, movetoworkspace, 9"
      ];

      bindm = [
        "$mod, mouse:272, movewindow"
        "$mod, mouse:273, resizewindow"
      ];

      binde = [
        ", XF86AudioRaiseVolume, exec, pamixer -i 5"
        ", XF86AudioLowerVolume, exec, pamixer -d 5"
        ", XF86AudioMute, exec, pamixer -t"
        ", XF86MonBrightnessUp, exec, brightnessctl set +5%"
        ", XF86MonBrightnessDown, exec, brightnessctl set 5%-"
      ];
    };
  };

  services.dunst = {
    enable = true;
    settings = {
      global = {
        follow = "mouse";
        width = 300;
        origin = "top-right";
        offset = "10x50";
        corner_radius = 10;
        frame_color = "#cba6f7";
        font = "JetBrainsMono Nerd Font 10";
      };
      urgency_low = {
        background = "#1e1e2e";
        foreground = "#cdd6f4";
      };
      urgency_normal = {
        background = "#1e1e2e";
        foreground = "#cdd6f4";
      };
      urgency_critical = {
        background = "#1e1e2e";
        foreground = "#f38ba8";
        frame_color = "#f38ba8";
      };
    };
  };
}
