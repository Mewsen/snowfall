{ inputs, ... }:
{
  den.aspects.hardware.framework.intel-ultra-3 = {
    nixos.imports = [
      inputs.nixos-hardware.nixosModules.framework-intel-core-ultra-series3
    ];
  };
}
