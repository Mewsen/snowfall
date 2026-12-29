{
  den.aspects.disk.btrfs-snapshots.nixos = {
    fileSystems = {
      "/".options = [ "noatime" ];
      "/home".options = [ "noatime" ];
      "/nix".options = [ "noatime" ];
    };

    systemd.tmpfiles.settings.snapper."/home/.snapshots".v = {
      mode = "0750";
      user = "root";
      group = "root";
    };

    services.snapper.configs.home = {
      SUBVOLUME = "/home";
      TIMELINE_CREATE = true;
      TIMELINE_CLEANUP = true;
      TIMELINE_LIMIT_HOURLY = 10;
      TIMELINE_LIMIT_DAILY = 7;
      TIMELINE_LIMIT_WEEKLY = 4;
      TIMELINE_LIMIT_MONTHLY = 0;
      TIMELINE_LIMIT_YEARLY = 0;
    };
  };
}
