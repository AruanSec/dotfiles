# NixOS config: nixosimac

Flake-based NixOS setup in `~/nixos-config`, with home-manager loaded as a NixOS module. One rebuild applies both system and user changes.

Run all commands from `~/nixos-config`.

## Files

| File | Purpose |
|---|---|
| `flake.nix` | Inputs (nixpkgs, home-manager) and the `nixosimac` host |
| `flake.lock` | Pinned versions. Commit it. |
| `configuration.nix` | System settings and packages |
| `hardware-configuration.nix` | Generated hardware settings |
| `home.nix` | User settings and packages |

## Add or remove a package

1. Edit `environment.systemPackages` (system) or `home.packages` (user).
2. Run `git add` on any new files. The flake ignores untracked files.
3. Apply:

```bash
sudo nixos-rebuild switch --flake .#nixosimac
```

## Update packages (same release)

```bash
nix flake update
nixos-rebuild build --flake .#nixosimac               # build only
nix store diff-closures /run/current-system ./result  # review changes
sudo nixos-rebuild switch --flake .#nixosimac         # apply
git commit -am "flake: update inputs"
git push origin main
```

## Upgrade to a new release

1. Commit your working config.
2. Read the [release notes](https://nixos.org/manual/nixos/unstable/release-notes) for each release you're crossing.
3. In `flake.nix`, change **both** release numbers (`nixos-XX.YY` and `release-XX.YY`) to the new one.
4. Run:

```bash
nix flake update
sudo nixos-rebuild boot --flake .#nixosimac
sudo reboot
```

5. Check with `nixos-version`, then commit and push.

Do not change `system.stateVersion` or `home.stateVersion`.

## Roll back

Pick an older generation in the boot menu, or run:

```bash
sudo nixos-rebuild switch --rollback
```

This does not change your files. To undo uncommitted flake changes:

```bash
git restore flake.nix flake.lock
```

## Clean up old generations (manual)

Clean up only after the current system has booted and works, for example a few days after an upgrade, or when disk space is low.

```bash
nixos-rebuild list-generations    # see what you have
df -h / /boot                     # check free space

# keep the 5 most recent system generations
sudo nix-env --delete-generations +5 --profile /nix/var/nix/profiles/system

# remove your user's generations older than 14 days
nix-collect-garbage --delete-older-than 14d

# free unused files, then update the boot menu
sudo nix-collect-garbage
sudo nixos-rebuild boot --flake .#nixosimac
```

**Avoid** `sudo nix-collect-garbage -d` unless you mean it. It deletes all old system generations, leaving nothing to roll back to.
