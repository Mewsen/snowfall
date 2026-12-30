{ den, lib, ... }:
{
  den.aspects.apps.steam = { host, ... }: {
    nixos = {
      programs.steam.enable = true;

      systemd.tmpfiles.rules = lib.optional (host.hasAspect den.aspects.disk.btrfs-subvolumes) "v /home/mewsen/.local/share/Steam :0755 mewsen users";
    };
  };
}
