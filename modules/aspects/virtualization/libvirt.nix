{ den, lib, ... }:
{
  den.aspects.virtualization.libvirt = { host, ... }: {
    nixos =
      { config, pkgs, ... }:
      {
        programs.virt-manager.enable = config.services.graphical-desktop.enable;

        virtualisation.libvirtd = {
          enable = true;
          qemu = {
            package = pkgs.qemu_kvm;
            runAsRoot = false;
          };
        };

        systemd.tmpfiles.rules = lib.optionals (host.hasAspect den.aspects.disk.btrfs-subvolumes) [
          "v /var/lib/libvirt/images :0711 root root"
          "h /var/lib/libvirt/images - - - - +C"
        ];
      };
  };
}
