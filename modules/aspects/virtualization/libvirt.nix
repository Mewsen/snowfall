{ den, lib, ... }:
{
  den.aspects.virtualization.libvirt = { host, ... }: {
    nixos =
      { config, pkgs, ... }:
      lib.mkMerge [
        {
          virtualisation.libvirtd = {
            enable = true;
            qemu = {
              package = pkgs.qemu_kvm;
              runAsRoot = false;
            };
          };
        }

        (lib.mkIf config.services.graphical-desktop.enable {
          programs.virt-manager.enable = true;
        })

        (lib.mkIf (host.hasAspect den.aspects.disk.btrfs-subvolumes) {
          systemd.tmpfiles.rules = [
            "v /var/lib/libvirt/images :0711 root root"
            "h /var/lib/libvirt/images - - - - +C"
          ];
        })
      ];
  };
}
