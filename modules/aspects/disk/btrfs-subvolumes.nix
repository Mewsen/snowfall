{
  den.aspects.disk.btrfs-subvolumes.nixos.systemd.tmpfiles.rules = [
    "v /home/mewsen/.cache :0700 mewsen users"
    "d /home/mewsen/.local :0755 mewsen users"
    "d /home/mewsen/.local/share :0755 mewsen users"
  ];
}
