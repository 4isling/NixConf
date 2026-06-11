# NixConf

Modular NixOS configuration using flakes, home-manager, and sops-nix.

## Hosts

| Host | Hostname | DE | Description |
|------|----------|----|-------------|
| `laptop` | nixos-laptop | Hyprland | Laptop with dev tools (Docker, PostgreSQL, MySQL) |
| `main_pc` | MainLinux | GNOME | Main desktop PC, gaming + dev |
| `server` | nixos-server | — | Headless server with containers and services |

## Structure

```
.
├── flake.nix                    # Entry point — defines all hosts
├── lib/mkHost.nix               # Helper to create host configurations
├── hosts/
│   ├── common/                  # Shared across all hosts (boot, locale, user, base packages)
│   ├── laptop/                  # Laptop-specific config + home-manager
│   ├── main_pc/                 # Main PC config + home-manager
│   └── server/                  # Server config + home-manager
├── modules/
│   ├── nixos/
│   │   ├── desktop/             # Desktop modules (audio, fonts, gnome, hyprland, kde)
│   │   ├── secrets/             # sops-nix secrets wiring
│   │   └── server/              # Server services and containers
│   └── home-manager/
│       ├── shell/               # zsh, starship
│       ├── desktop/             # Hyprland, waybar, dunst, wofi
│       ├── programs/            # git, kitty, neovim
│       ├── devtools/            # Rust, Python, Java, Web, Claude
│       └── gaming/              # Steam, gamemode
├── themes/stylix.nix            # System-wide theming
├── secrets/                     # Encrypted secrets (sops)
└── wallpapers/
```

## Usage

Build and switch to a host configuration:

```bash
sudo nixos-rebuild switch --flake .#laptop
sudo nixos-rebuild switch --flake .#main_pc
sudo nixos-rebuild switch --flake .#server
```

## Secrets

Secrets are managed with [sops-nix](https://github.com/Mic92/sops-nix). See [README-secrets.md](README-secrets.md) for setup instructions.

```bash
# Enter the dev shell with sops tools
nix develop

# Edit secrets
sops secrets/secrets.yaml
```

## Adding a new host

1. Create a directory under `hosts/<name>/` with `default.nix`, `hardware-configuration.nix`, and `home.nix`
2. Add the host to `flake.nix` using `mkHost`
3. Import the DE module you want (`gnome.nix`, `hyprland.nix`, or `kde.nix`) in your host's `default.nix`
4. Add your machine's age key to `.sops.yaml` and re-encrypt secrets