{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Active stacks started automatically at boot (syncthing stays manual profile)
  activeStacks = [
    "docktail"
    "plex"
    "slskd"
    "monerod"
    "vaultwarden"
    "forgejo"
    "runner"
    "miniflux"
    "lidarr"
    "qbittorrent"
    "calibre"
    "linkding"
    "uptime"
    "glance"
    "booru"
    "radio"
    "enchiridion"
    "4get"
    "binternet"
  ];

  # Stacks with registry-backed images updated by apollo-compose-update (excludes local builds)
  autoUpdateStacks = [
    "docktail"
    "plex"
    "slskd"
    "monerod"
    "vaultwarden"
    "forgejo"
    "runner"
    "miniflux"
    "lidarr"
    "qbittorrent"
    "calibre"
    "linkding"
    "uptime"
    "glance"
    "booru"
    "4get"
    "binternet"
  ];

  allStacks = activeStacks ++ [ "syncthing" ];

  mkComposeService = name: {
    name = "compose-${name}";
    value = {
      description = "Docker Compose stack: ${name}";
      wantedBy = [ "multi-user.target" ];
      after = [
        "docker.service"
        "apollo-docker-networks.service"
        "tailscaled.service"
        "network-online.target"
      ] ++ lib.optionals (name == "plex") [
        "nvidia-control-devices.service"
        "nvidia-container-toolkit-cdi-generator.service"
      ];
      requires = [
        "docker.service"
        "apollo-docker-networks.service"
      ];
      unitConfig = {
        RequiresMountsFor = [
          "/srv"
          "/mnt/plexy"
          "/mnt/timemachine"
        ];
      };
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        WorkingDirectory = "/srv/${name}";
        ExecStart = "${pkgs.docker}/bin/docker compose -f /srv/${name}/compose.yml up -d --remove-orphans";
        ExecStop = "${pkgs.docker}/bin/docker compose -f /srv/${name}/compose.yml stop";
      };
    };
  };
in
{
  # Ensure /srv directories, /srv/secrets, /root/srv compatibility symlink, and declarative compose.yml links
  systemd.tmpfiles.rules =
    [
      "d /srv 0755 root root -"
      "d /srv/secrets 0700 root root -"
      "d /srv/.snapshots 0700 root root -"
      "L+ /root/srv - - - - /srv"
    ]
    ++ map (name: "d /srv/${name} 0755 root root -") allStacks
    ++ map (name: "L+ /srv/${name}/compose.yml - - - - ${./compose/${name}/compose.yml}") allStacks;

  systemd.services =
    (builtins.listToAttrs (map mkComposeService activeStacks))
    // {
      # Ensure shared internal Docker networks exist before stacks start
      apollo-docker-networks = {
        description = "Create shared Docker bridge networks for apollo";
        after = [ "docker.service" ];
        requires = [ "docker.service" ];
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = pkgs.writeShellScript "apollo-docker-networks" ''
            set -euo pipefail
            for net in media monitoring; do
              if ! ${pkgs.docker}/bin/docker network inspect "$net" >/dev/null 2>&1; then
                ${pkgs.docker}/bin/docker network create "$net"
              fi
            done
          '';
        };
      };
      # Nightly atomic Btrfs snapshot of /srv + online DB dump hooks + Restic backup to /mnt/plexy
      apollo-srv-backup = {
        description = "Atomic Btrfs snapshot and Restic backup of /srv";
        after = [ "docker.service" ];
        unitConfig.RequiresMountsFor = [
          "/srv"
          "/mnt/plexy"
        ];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = pkgs.writeShellScript "apollo-srv-backup" ''
            set -euo pipefail
            TS="$(${pkgs.coreutils}/bin/date +%Y-%m-%d_%H%M%S)"
            SNAP="/srv/.snapshots/nightly-$TS"

            # Online DB dumps before snapshot
            if ${pkgs.docker}/bin/docker ps -q -f name='^rss-db$' | grep -q .; then
              ${pkgs.docker}/bin/docker exec rss-db pg_dump -U miniflux -Fc miniflux > /srv/miniflux/miniflux-latest.pgdump
            fi
            if [ -f /srv/vaultwarden/data/db.sqlite3 ]; then
              ${pkgs.sqlite}/bin/sqlite3 /srv/vaultwarden/data/db.sqlite3 ".backup '/srv/vaultwarden/data/db.sqlite3.backup'"
            fi

            ${pkgs.btrfs-progs}/bin/btrfs subvolume snapshot -r /srv "$SNAP"

            # Keep last 7 local Btrfs snapshots
            ${pkgs.coreutils}/bin/ls -1dt /srv/.snapshots/nightly-* 2>/dev/null | ${pkgs.coreutils}/bin/tail -n +8 | while read -r old; do
              ${pkgs.btrfs-progs}/bin/btrfs subvolume delete "$old" || true
            done

            # Push deduplicated backup to /mnt/plexy/backups/apollo-srv if restic password file exists
            if [ -f /srv/secrets/restic-password ]; then
              export RESTIC_REPOSITORY="/mnt/plexy/backups/apollo-srv"
              export RESTIC_PASSWORD_FILE="/srv/secrets/restic-password"
              if ! ${pkgs.restic}/bin/restic snapshots >/dev/null 2>&1; then
                ${pkgs.restic}/bin/restic init
              fi
              ${pkgs.restic}/bin/restic backup "$SNAP" --tag nightly --exclude '*/cache/*' --exclude '*/Cache/*'
              ${pkgs.restic}/bin/restic forget --keep-daily 7 --keep-weekly 4 --keep-monthly 6 --prune
            fi
          '';
        };
      };

      # Weekly snapshot-backed container update (replaces archived containrrr/watchtower)
      apollo-compose-update = {
        description = "Pre-snapshot and update registry-backed Docker Compose stacks";
        after = [ "docker.service" "network-online.target" ];
        unitConfig.RequiresMountsFor = [ "/srv" ];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = pkgs.writeShellScript "apollo-compose-update" ''
            set -euo pipefail
            TS="$(${pkgs.coreutils}/bin/date +%Y-%m-%d_%H%M%S)"
            SNAP="/srv/.snapshots/pre-update-$TS"
            ${pkgs.btrfs-progs}/bin/btrfs subvolume snapshot -r /srv "$SNAP"

            # Keep last 4 pre-update snapshots
            ${pkgs.coreutils}/bin/ls -1dt /srv/.snapshots/pre-update-* 2>/dev/null | ${pkgs.coreutils}/bin/tail -n +5 | while read -r old; do
              ${pkgs.btrfs-progs}/bin/btrfs subvolume delete "$old" || true
            done

            for stack in ${lib.concatStringsSep " " autoUpdateStacks}; do
              echo "Updating stack: $stack"
              ${pkgs.docker}/bin/docker compose -f "/srv/$stack/compose.yml" pull --quiet || true
              ${pkgs.docker}/bin/docker compose -f "/srv/$stack/compose.yml" up -d --remove-orphans
            done

            ${pkgs.docker}/bin/docker image prune -f
          '';
        };
      };
    };

  systemd.timers = {
    apollo-srv-backup = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "03:30";
        Persistent = true;
      };
    };

    apollo-compose-update = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "Sun 05:00";
        Persistent = true;
      };
    };
  };
}
