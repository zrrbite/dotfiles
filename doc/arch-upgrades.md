# Big Arch upgrades on a small root partition

How to run a long-overdue `pacman -Syu` when `/` is nearly full but `/home` has
room. Written after 2026-12-30: 718 pending packages, a 20 GB root with 1.5 GB
free, and two configs that broke. For a small, regular upgrade, plain
`sudo pacman -Syu` is enough.

## The one rule: upgrade everything or nothing

Never `pacman -Sy <package>`. That is a partial upgrade, which Arch doesn't
support. The signs that a full upgrade is due:

- **404 from every mirror:** the local package database is old, and the files
  it names are gone.
- **"exists in filesystem" conflicts** between system packages, such as
  `libgcc` and `gcc-libs`: packages were split or merged since.

## 1. Check the space

```bash
df -h / /home
du -sh /var/cache/pacman/pkg
```

pacman needs room for the download **and** for what the packages grow by. It
prints both ("Total Download Size", "Net Upgrade Size") before asking to go on.
In 2026-12 that was 3.1 GB and 2.0 GB.

## 2. Upgrade, with the downloads on /home

```bash
sudo pacman -Scc                  # y to both: empties the cache on /
sudo mkdir -p /home/pkgcache
sudo pacman -Syu --cachedir /home/pkgcache
```

- **Not inside your home folder.** pacman downloads as the user `alpm`
  (`DownloadUser` in `/etc/pacman.conf`), which can't enter a private
  `/home/<you>`. `~/pkgcache` fails with "Permission denied".
- **`-Scc` removes the old versions** you would downgrade to. Skip it if `/`
  has room for the net upgrade size anyway.
- New packages can go on the same line: `sudo pacman -Syu --cachedir
  /home/pkgcache <package>`.

To make it permanent on a machine, set `CacheDir = /home/pkgcache/` in
`/etc/pacman.conf`. That file isn't in this repo. Then clean the cache now and
then, since it only grows.

## 3. Before rebooting

```bash
pacman -Q linux
ls -la /boot                      # vmlinuz and initramfs dated today
grep -iE 'error|warning' /var/log/pacman.log | tail
```

## 4. After rebooting

An upgrade can change a config format. These check without changing anything:

```bash
Hyprland --verify-config -c ~/.config/hypr/hyprland.lua
hyprctl configerrors
foot --check-config
find /etc -name '*.pacnew' 2>/dev/null    # new defaults to merge by hand
```

If the desktop looks like a stock install, look for a config file the program
generated itself: Hyprland 0.57 ignored `hyprland.conf` and wrote its own
`hyprland.lua`. Stow links the folder, so it shows up in this repo's
`git status`.

## 5. Clean up

Once everything has worked for a while:

```bash
sudo rm -rf /home/pkgcache
```

Until then it holds the new packages. With `CacheDir` pointing there, keep the
folder and use `sudo pacman -Sc` instead.
