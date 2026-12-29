{ inputs, ... }:
{
  den.aspects.disk.disko.nixos.imports = [
    inputs.disko.nixosModules.disko
  ];
}
