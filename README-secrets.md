# Secrets management (sops-nix + age)

Secrets in this repo are encrypted with [sops](https://github.com/getsops/sops)
using [age](https://github.com/FiloSottile/age) keys. The encrypted file
`secrets/secrets.yaml` is **safe to commit to a public repo** — only the values
are encrypted, and only the keys listed in `.sops.yaml` can decrypt them.

## Who can decrypt what

- **Admins** (humans who edit secrets) — your personal age key at
  `~/.config/sops/age/keys.txt`. The public half is in `.sops.yaml` as
  `&admin_sam`.
- **Hosts** (machines that decrypt at boot) — each host's age key is derived
  automatically from its SSH host key (`/etc/ssh/ssh_host_ed25519_key`). No
  separate key file is copied onto the machine.

At activation, sops-nix decrypts secrets into `/run/secrets/*` (tmpfs,
root-only). Nothing decrypted ever touches the Nix store or git.

## Day-to-day: editing secrets

```bash
nix develop          # drops you into a shell with sops/age/ssh-to-age/mkpasswd
sops secrets/secrets.yaml
```

`sops` opens your `$EDITOR` with the decrypted content; on save it re-encrypts.
`SOPS_AGE_KEY_FILE` is set by the devshell to `~/.config/sops/age/keys.txt`.

### Consuming a secret in NixOS

```nix
sops.secrets."server/homelab_password_hash" = { };        # declare it
# ...then reference its on-disk path:
config.sops.secrets."server/homelab_password_hash".path   # -> /run/secrets/server/homelab_password_hash
```

For **user passwords** add `neededForUsers = true;` so it is decrypted before
users are created (see `hosts/server/configuration.nix`).

## Adding the server (or any new machine)

1. On the new machine, print its SSH host public key:
   ```bash
   cat /etc/ssh/ssh_host_ed25519_key.pub
   ```
2. On your laptop, convert it to an age recipient:
   ```bash
   nix develop -c sh -c 'echo "<that pubkey>" | ssh-to-age'
   ```
3. Put the resulting `age1...` value into `.sops.yaml` (uncomment/replace the
   `&host_server` line and add `*host_server` to the `creation_rules`).
4. Re-encrypt existing secrets to the new recipient set:
   ```bash
   nix develop -c sops updatekeys secrets/secrets.yaml
   ```
5. Commit `.sops.yaml` and `secrets/secrets.yaml`.

## Adding another admin (e.g. a second laptop)

```bash
nix develop -c age-keygen -o ~/.config/sops/age/keys.txt   # on the new machine
nix develop -c age-keygen -y ~/.config/sops/age/keys.txt   # prints its public key
```
Add that public key to `.sops.yaml` under admins, then
`sops updatekeys secrets/secrets.yaml`.

## Rotating the server password

```bash
nix develop
NEWHASH=$(mkpasswd -m yescrypt)          # prompts for the new password
sops secrets/secrets.yaml                # set server.homelab_password_hash to $NEWHASH
```
Then `nixos-rebuild switch` on the server.

## Recovery / threat model

- Losing **all** admin private keys means you can no longer edit secrets (you'd
  re-create them). Keep `~/.config/sops/age/keys.txt` backed up offline.
- Reinstalling a host generates a new SSH host key → its old age key changes.
  Re-run the "Adding the server" steps with the new key, or restore the old
  `/etc/ssh/ssh_host_ed25519_key` from backup before rebuilding.
- The encrypted `secrets/secrets.yaml` leaking is not a breach by itself —
  AES-256-GCM + age protects the values. The risk is a leaked **private** key.
