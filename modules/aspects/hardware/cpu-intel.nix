{ den, ... }:
{
  den.aspects.hardware.cpu.intel = { host, ... }: {
    nixos =
      { lib, ... }:
      lib.mkMerge [
        { hardware.cpu.intel.updateMicrocode = true; }

        (lib.mkIf (host.hasAspect den.aspects.virtualization.libvirt) {
          boot.kernelModules = [ "kvm-intel" ];
        })
      ];
  };
}
