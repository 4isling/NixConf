# modules/home-manager/devtools/rust.nix
# Rust development environment

{ config, pkgs, lib, ... }:

{
  options.my.devtools.rust = {
    enable = lib.mkEnableOption "Rust development environment";

    includeZed = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Include Zed editor";
    };

    includeBevy = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Include Bevy game engine dependencies";
    };

    includeEmbedded = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Include ESP32 (Xtensa) embedded flashing tools (espflash, espup, esp-generate)";
    };
  };

  config = lib.mkIf config.my.devtools.rust.enable {
    home.packages = with pkgs; [
      # Rust toolchain (via rustup for flexibility)
      rustup

      # Cargo extensions
      cargo-edit       # cargo add/rm/upgrade
      cargo-watch      # Watch and rebuild
      cargo-expand     # Macro expansion
      cargo-outdated   # Check outdated deps
      cargo-audit      # Security audit
      cargo-flamegraph # Performance profiling
      cargo-nextest    # Better test runner
      cargo-make       # Task runner
      cargo-generate   # Project templates

      # Build dependencies
      pkg-config
      openssl
      openssl.dev

      # Faster linking
      mold
      clang

      # Compilation cache
      sccache

      # Code quality
      bacon  # Background checker
      tokei  # Line counter

      # Rustlings for learning
      rustlings
    ] ++ lib.optionals config.my.devtools.rust.includeZed [
      zed-editor
    ] ++ lib.optionals config.my.devtools.rust.includeEmbedded [
      # ESP32-S3 (Xtensa) flashing & monitoring. The Xtensa rustc/gcc/clang
      # themselves come from `espup install` (no upstream Xtensa support);
      # nix-ld (set in the host config) lets those prebuilt binaries run.
      espflash       # flash + serial monitor (used as the `cargo run` runner)
      espup          # installs/manages the Xtensa esp toolchain
      esp-generate   # project templates (esp-generate --chip esp32s3 <name>)
      pkg-config     # already present above, harmless if deduped
    ] ++ lib.optionals config.my.devtools.rust.includeBevy [
      # Bevy dependencies
      udev
      alsa-lib
      vulkan-loader
      
      # X11
      xorg.libX11
      xorg.libXcursor
      xorg.libXi
      xorg.libXrandr
      
      # Wayland
      libxkbcommon
      wayland
    ];

    # Rust-specific environment variables
    home.sessionVariables = {
      CARGO_TARGET_X86_64_UNKNOWN_LINUX_GNU_LINKER = "clang";
      CARGO_TARGET_X86_64_UNKNOWN_LINUX_GNU_RUSTFLAGS = "-C link-arg=-fuse-ld=mold";
      RUSTC_WRAPPER = "${pkgs.sccache}/bin/sccache";
      RUST_SRC_PATH = "${pkgs.rust.packages.stable.rustPlatform.rustLibSrc}";
    } // lib.optionalAttrs config.my.devtools.rust.includeBevy {
      # Bevy runtime library path
      LD_LIBRARY_PATH = lib.makeLibraryPath (with pkgs; [
        udev
        alsa-lib
        vulkan-loader
        libxkbcommon
        wayland
      ]);
    };

    home.sessionPath = [
      "$HOME/.cargo/bin"
    ];

    # Rust aliases
    programs.zsh.shellAliases = {
      cb = "cargo build";
      cbr = "cargo build --release";
      cr = "cargo run";
      crr = "cargo run --release";
      ct = "cargo test";
      ctn = "cargo nextest run";
      cc = "cargo check";
      ccl = "cargo clippy";
      cw = "cargo watch -x check";
      cdoc = "cargo doc --open";
      cnew = "cargo new";
      cinit = "cargo init";
    };

    # Zed configuration (if enabled)
    xdg.configFile."zed/settings.json" = lib.mkIf config.my.devtools.rust.includeZed {
      text = builtins.toJSON {
        theme = "One Dark";
        ui_font_size = 14;
        buffer_font_size = 14;
        buffer_font_family = "JetBrainsMono Nerd Font";
        vim_mode = false;
        tab_size = 4;
        soft_wrap = "editor_width";

        languages = {
          Rust = {
            tab_size = 4;
            formatter = "language_server";
            format_on_save = "on";
          };
        };

        lsp = {
          rust-analyzer = {
            initialization_options = {
              checkOnSave.command = "clippy";
              cargo.allFeatures = true;
              procMacro.enable = true;
            };
          };
        };

        terminal.shell.program = "zsh";
      };
    };

    # Add rust-analyzer to neovim
    programs.neovim.extraPackages = [ pkgs.rust-analyzer ];

    programs.neovim.extraLuaConfig = lib.mkAfter ''
      -- Rust LSP
      require('lspconfig').rust_analyzer.setup{
        settings = {
          ['rust-analyzer'] = {
            checkOnSave = { command = "clippy" },
            cargo = { allFeatures = true },
            procMacro = { enable = true },
          }
        }
      }
    '';
  };
}
