{ ... }:
{
  disko.devices = {
    disk.ssd = {
      type = "disk";
      device = "/dev/disk/by-id/ata-Patriot_P220_512GB_P220PBBB240913000237";
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            size = "1G";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [
                "fmask=0077"
                "dmask=0077"
              ];
            };
          };
          swap = {
            size = "16G";
            content = {
              type = "swap";
              randomEncryption = true;
            };
          };
          root = {
            size = "100%";
            content = {
              type = "btrfs";
              extraArgs = [ "-f" ];
              subvolumes = {
                "@" = {
                  mountpoint = "/";
                  mountOptions = [
                    "compress=zstd:3"
                    "noatime"
                  ];
                };
                "@nix" = {
                  mountpoint = "/nix";
                  mountOptions = [
                    "compress=zstd:3"
                    "noatime"
                  ];
                };
                "@srv" = {
                  mountpoint = "/srv";
                  mountOptions = [
                    "compress=zstd:3"
                    "noatime"
                  ];
                };
                "@docker" = {
                  mountpoint = "/var/lib/docker";
                  mountOptions = [
                    "noatime"
                  ];
                };
                "@monero" = {
                  mountpoint = "/var/lib/monero";
                  mountOptions = [
                    "nodatacow"
                    "noatime"
                  ];
                };
              };
            };
          };
        };
      };
    };
  };
}
