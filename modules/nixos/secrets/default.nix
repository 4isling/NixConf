# modules/nixos/secrets/default.nix
# Central sops-nix wiring shared by every host.
#
# How decryption works on a machine:
#   - Each host has an SSH host key at /etc/ssh/ssh_host_ed25519_key.
#   - sops-nix derives an age identity from that key automatically
#     (sops.age.sshKeyPaths below) and uses it to decrypt secrets at
#     activation time into /run/secrets/* (tmpfs, root-only by default).
#   - Nothing secret is ever stored in the Nix store or the git repo.
#
# To grant a NEW machine access you re-encrypt the secrets file to its age
# key — see .sops.yaml at the repo root and README-secrets.md.
{ config, lib, ... }:

{
  sops = {
    # The encrypted file that ships in the repo. Individual secrets are
    # selected from it per-host via `sops.secrets.<name>` (see below / hosts).
    defaultSopsFile = ../../../secrets/secrets.yaml;
    defaultSopsFormat = "yaml";

    # Derive this host's decryption identity from its SSH host key.
    # No separate key material has to be copied onto the box.
    age = {
      sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
      # Don't auto-generate a separate age key; we rely on the SSH host key.
      generateKey = false;
    };
  };
}
