# Racketeer desktop migration

Build without activating:

```sh
nix build --no-link 'path:.#nixosConfigurations.racketeer.config.home-manager.users.penny.home.activationPackage'
```

Run from the repo root. The `path:` reference includes new files before they
are tracked by Git.

- Back up `~/.config` and `~/.zshrc` before the first activation. Home Manager
  uses `.HMBackup` for files it replaces and stops if a backup already exists.
  Other autostart entries are not managed by this migration.
- The wallpaper, cursor, color scheme, and window decoration use pinned
  upstream sources. Keep your local wallpaper copy if you want to edit it.
- `racketeer.replacePlasmaPanel` defaults to `false`. Before setting it to
  `true` in `home/racketeer/home.nix`, back up
  `~/.config/plasma-org.kde.plasma.desktop-appletsrc` and export any notes you
  want to keep. Plasma Manager replaces the panel and desktop applet layout,
  including existing desktop widgets. It does not need `overrideConfig`.
- Git signing uses the existing `~/.ssh/github_sign` key. The key and Git
  credential storage are not managed here. The JetBrains URL handler requires
  the installer-provided `jetbrainsd.desktop`.
- Zed merges declared settings into its writable `settings.json`. Existing
  local SSH connections and sandbox settings are not copied into this repo.
