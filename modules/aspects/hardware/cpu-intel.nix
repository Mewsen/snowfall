{
  den.aspects.hardware.cpu.intel.nixos =
    { config, lib, ... }:
    {
      boot.kernelModules = lib.optional config.virtualisation.libvirtd.enable "kvm-intel";
      hardware.cpu.intel.updateMicrocode = true;
    };
}
