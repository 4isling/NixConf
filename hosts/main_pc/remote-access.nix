# hosts/main_pc/remote-access.nix
# Remote control of this machine (host "main_pc") from the office Windows PC
# over a WireGuard tunnel: SSH, Sunshine/Moonlight desktop streaming, and
# scrcpy/ADB for the OnePlus phone plugged into this machine.
#
# Port 40820 is deliberately inside the Bouygues shared-IPv4 allowed range
# (32768-40959) and unrestricted over IPv6, so the same port works whichever
# route the client uses.
#
# The WireGuard private key is NOT declarative: it lives at
# /etc/wireguard/private.key (root:600, generated out-of-band). Only the
# interface *references* it via privateKeyFile, so nothing secret hits git.

{ config, pkgs, lib, username, ... }:

let
  wgPort = 40820;

  # Client public keys generated on each client (`wg genkey | wg pubkey`).
  # A peer is only listed once its real key is known — a placeholder string is
  # not a valid WireGuard key and would be rejected.
  laptopPublicKey = "QG/iHFc7PEcDCwUKAZPNNEki9rLugg0A4Hvjf0Ndi20="; # test client (laptop over 5G)
  # officePcPublicKey = "..."; # office Windows PC -> 10.0.0.2
  # phonePublicKey = "...";    # OnePlus phone     -> 10.0.0.3

  # Sunshine / Moonlight fixed ports (base port 47989).
  sunshineTcpPorts = [ 47984 47989 47990 48010 ];
  sunshineUdpPorts = [ 47998 47999 48000 48002 48010 ];

  # On-demand launcher: brings the tunnel up, shows a live status window
  # (connected peers via `wg show`), and tears everything back down the moment
  # the window is closed or you hit Ctrl-C. WireGuard is never started at boot.
  wgRemote = pkgs.writeShellApplication {
    name = "wg-remote";
    runtimeInputs = [ pkgs.wireguard-tools pkgs.systemd pkgs.coreutils ];
    text = ''
      TUNNEL_UNIT="wireguard-wg0.target"

      cleanup() {
        echo
        echo "Tearing down WireGuard + remote access..."
        sudo systemctl stop "$TUNNEL_UNIT" || true
        echo "Disconnected."
        sleep 1
      }
      trap cleanup EXIT
      trap 'exit 0' INT TERM HUP

      echo "Bringing up WireGuard tunnel ($TUNNEL_UNIT)..."
      sudo systemctl start "$TUNNEL_UNIT"

      while true; do
        clear
        echo "======================================================"
        echo "  WireGuard remote access is ACTIVE"
        echo "  Close this window (or Ctrl-C) to disconnect."
        echo "======================================================"
        echo
        sudo wg show || echo "(tunnel not up yet)"
        echo
        echo "Sunshine/Moonlight reachable at 10.0.0.1 over the tunnel."
        echo "Refreshing every 2s..."
        sleep 2
      done
    '';
  };

  # Wrapper that opens the launcher in its own kitty window. Kept as a separate
  # script so the .desktop Exec key is a plain store path (the desktop spec
  # forbids quotes/spaces in Exec).
  wgRemoteLauncher = pkgs.writeShellScript "wg-remote-window" ''
    exec ${pkgs.kitty}/bin/kitty --title "WireGuard Remote" -e ${wgRemote}/bin/wg-remote
  '';

  # Desktop entry so it can be launched from the app grid; opens in a kitty
  # window whose lifetime controls the tunnel.
  wgRemoteDesktop = pkgs.makeDesktopItem {
    name = "wg-remote";
    desktopName = "WireGuard Remote";
    comment = "Start WireGuard + remote access; close the window to disconnect";
    exec = "${wgRemoteLauncher}";
    icon = "network-vpn";
    terminal = false;
    categories = [ "Network" ];
  };
in
{
  # ------------------------------------------------------------------
  # WireGuard server
  # ------------------------------------------------------------------
  networking.wireguard.interfaces.wg0 = {
    ips = [ "10.0.0.1/24" ];
    listenPort = wgPort;
    privateKeyFile = "/etc/wireguard/private.key";

    peers = [
      {
        # Laptop (test client, tethered to phone 5G)
        publicKey = laptopPublicKey;
        allowedIPs = [ "10.0.0.4/32" ];
      }
      # {
      #   # Office Windows PC
      #   publicKey = officePcPublicKey;
      #   allowedIPs = [ "10.0.0.2/32" ];
      # }
      # {
      #   # OnePlus phone (tested in 4G)
      #   publicKey = phonePublicKey;
      #   allowedIPs = [ "10.0.0.3/32" ];
      # }
    ];
  };

  # Do NOT bring WireGuard up at boot. The module wires wireguard-wg0.target
  # into multi-user.target; drop that so the tunnel only starts on demand:
  #   sudo systemctl start wireguard-wg0.target   # up
  #   sudo systemctl stop  wireguard-wg0.target   # down
  systemd.targets.wireguard-wg0.wantedBy = lib.mkForce [ ];

  # Expose only the WireGuard port to the outside world.
  networking.firewall.allowedUDPPorts = [ wgPort ];

  # ------------------------------------------------------------------
  # SSH: key-only authentication
  # (openssh is enabled in hosts/common; TCP 22 is already open there.)
  # ------------------------------------------------------------------
  services.openssh.settings = {
    PasswordAuthentication = false;
    KbdInteractiveAuthentication = false;
  };

  users.users.${username}.openssh.authorizedKeys.keys = [
    # This machine's own key (as requested). To SSH *from* the office PC,
    # append that machine's public key on a new line here too.
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGV5ZTj+OhnP49Md1bSTvYwFmnOvaCK+NEHzN686nSMA"
  ];

  # ------------------------------------------------------------------
  # Sunshine: desktop streaming (Wayland/GNOME capture)
  # Ports are scoped to wg0 only, never reachable on LAN/WAN.
  # ------------------------------------------------------------------
  services.sunshine = {
    enable = true;
    capSysAdmin = true; # required for KMS/Wayland screen capture
    openFirewall = false; # scoped to wg0 below instead
  };

  networking.firewall.interfaces."wg0" = {
    allowedTCPPorts = sunshineTcpPorts;
    allowedUDPPorts = sunshineUdpPorts;
  };

  # ------------------------------------------------------------------
  # Keep the machine awake so it stays reachable during the day.
  # Idle auto-suspend is disabled via GNOME dconf in home.nix; we do NOT
  # mask the systemd sleep targets (that also hides GNOME's power-off menu).
  # ------------------------------------------------------------------
  # Android control tooling (phone plugged into this machine).
  # systemd 258 handles adb uaccess udev rules automatically, so just ship
  # the tools: android-tools (adb) + scrcpy.
  # ------------------------------------------------------------------
  environment.systemPackages = with pkgs; [
    android-tools # adb
    scrcpy
    wireguard-tools # wg / wg-quick, for key generation and `wg show`
    wgRemote        # `wg-remote` on-demand launcher
    wgRemoteDesktop # "WireGuard Remote" app-grid entry
  ];
}
