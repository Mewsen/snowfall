{
  den.aspects.disk.btrfs-subvolumes.nixos.systemd.tmpfiles.rules = [
    "v /home/mewsen/.cache :0700 mewsen users"
    "d /home/mewsen/.local :0755 mewsen users"
    "d /home/mewsen/.local/share :0755 mewsen users"
    "v /home/mewsen/.local/share/Steam :0755 mewsen users"
    "v /home/mewsen/.local/share/containers :0700 mewsen users"
    "v /var/lib/libvirt/images :0711 root root"
    "h /var/lib/libvirt/images - - - - +C"
  ];
}
