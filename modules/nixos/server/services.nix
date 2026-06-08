# modules/nixos/server/services.nix
# Network services for homelab

{ config, pkgs, lib, username, ... }:

{
  # Samba (Windows file sharing)
  services.samba = {
    enable = true;
    openFirewall = true;
    settings = {
      global = {
        "workgroup" = "WORKGROUP";
        "server string" = "Homelab Server";
        "security" = "user";
      };
      shared = {
        "path" = "/srv/shared";
        "browseable" = "yes";
        "read only" = "no";
        "valid users" = username;
        "create mask" = "0644";
        "directory mask" = "0755";
      };
    };
  };

  # NFS (Linux/Unix file sharing)
  services.nfs.server = {
    enable = true;
    exports = ''
      /srv/nfs 10.0.0.0/24(rw,sync,no_subtree_check,no_root_squash)
    '';
  };

  # mDNS (local network discovery)
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    publish = {
      enable = true;
      addresses = true;
      domain = true;
      workstation = true;
    };
  };
}
