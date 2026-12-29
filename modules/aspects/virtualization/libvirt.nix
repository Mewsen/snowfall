{
  den.aspects.virtualization.libvirt.nixos =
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
    };
}
