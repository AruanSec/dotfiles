# NixOS flake + Home Manager

## 0. Check first
- `nixos-version`: this flake targets 26.11. If you are on an older release, the switch in step 4 also upgrades you. Read the release notes first.
- If `/etc/nixos/configuration.nix` still imports Home Manager (`<home-manager/nixos>` or a `fetchTarball`) or sets `home-manager.users`, remove those lines.

## 1. Enable flakes
Add to `/etc/nixos/configuration.nix`:

```nix
nix.settings.experimental-features = [ "nix-command" "flakes" ];
environment.systemPackages = [ pkgs.git ];  # or add git to your existing list
```

Then run `sudo nixos-rebuild switch`.

## 2. Build the repo
Put `flake.nix`, `home.nix` and `desktop.nix` in `~/dotfiles`, then:

```bash
cd ~/dotfiles
cp /etc/nixos/configuration.nix /etc/nixos/hardware-configuration.nix .
mkdir -p config
for d in nvim alacritty waybar hypr wofi; do
  if [ -e "config/$d" ]; then
    echo "skip $d: already in the repo"
  elif [ -e "$HOME/.config/$d" ]; then
    cp -rL "$HOME/.config/$d" "config/$d" && mv "$HOME/.config/$d" "$HOME/.config/$d.bak"
  else
    mkdir "config/$d"
    echo "note: no existing config for $d"
  fi
done
```

Run this from a terminal you can keep open: between now and step 4, apps will not find their config.

## 3. Set your names
Edit `flake.nix` and replace both `CHANGEME` values (`whoami`, `hostname`).

## 4. Switch
Flakes only see files that git tracks, so add them first.

```bash
git init
git add .
sudo nixos-rebuild build --flake .#$(hostname)    # test build, changes nothing
sudo nixos-rebuild switch --flake .#$(hostname)
git add flake.lock && git commit -m "flake + home-manager"
```

If `build` leaves a `result` link, delete it and keep it out of git.

## 5. Check
- `ls -l ~/.config/hypr` should show a symlink.
- Once everything works, delete the `~/.config/*.bak` folders.

## Later
- Edit dotfiles in `~/dotfiles/config/`. No rebuild needed.
- After changing a `.nix` file: `sudo nixos-rebuild switch --flake ~/dotfiles`
- Update packages: `nix flake update --flake ~/dotfiles`, then rebuild.
- Undo a bad switch: `sudo nixos-rebuild switch --rollback`, or pick an older generation at boot. This does not revert dotfile edits; use git for those.

## Watch out
- **Hyprland:** 0.57 drops `hyprland.conf` in favor of `hyprland.lua`. If you still use `.conf`, run `Hyprland --version` after switching and migrate if needed.
- **Neovim:** Mason's downloaded language servers often fail on NixOS. Add those servers to `home.packages` instead.
- **Secrets:** check `config/` and `configuration.nix` for tokens or password hashes before pushing the repo anywhere.
