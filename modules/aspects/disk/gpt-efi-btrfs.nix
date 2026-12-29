{ den, lib, ... }:
let
  btrfs = {
    type = "btrfs";
    subvolumes = {
      "/root" = {
        mountpoint = "/";
        mountOptions = [ "compress=zstd" ];
      };
      "/home" = {
        mountpoint = "/home";
        mountOptions = [ "compress=zstd" ];
      };
      "/nix" = {
        mountpoint = "/nix";
        mountOptions = [ "compress=zstd" ];
      };
    };
  };
in
{
  den.aspects.disk = {
    gpt-efi = {
      includes = [ den.aspects.disk.disko ];

      nixos =
        { config, ... }:
        {
          disko.devices.disk.main = {
            type = "disk";
            device = "/dev/snowfall-unselected";
            content = {
              type = "gpt";
              partitions = {
                ESP = {
                  label = "${config.networking.hostName}-ESP";
                  size = lib.mkDefault "1G";
                  type = "EF00";
                  content = {
                    type = "filesystem";
                    format = "vfat";
                    mountpoint = "/boot";
                    mountOptions = [ "umask=0077" ];
                  };
                };
                root = {
                  label = "${config.networking.hostName}-root";
                  size = lib.mkDefault "100%";
                };
              };
            };
          };
        };
    };

    gpt-efi-btrfs = {
      includes = [ den.aspects.disk.gpt-efi ];
      nixos.disko.devices.disk.main.content.partitions.root.content = btrfs;
    };

    gpt-efi-luks-btrfs = {
      includes = [ den.aspects.disk.gpt-efi ];
      nixos.disko.devices.disk.main.content.partitions.root.content = {
        type = "luks";
        name = "cryptroot";
        extraFormatArgs = [
          "--type"
          "luks2"
        ];
        settings.allowDiscards = true;
        content = btrfs;
      };
    };
  };
}
