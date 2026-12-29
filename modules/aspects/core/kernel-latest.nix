{
  den.aspects.core.kernel-latest.nixos =
    { pkgs, ... }:
    {
      boot.kernelPackages = pkgs.linuxPackages_latest;
    };
}
