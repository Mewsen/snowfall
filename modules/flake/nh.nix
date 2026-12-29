{ den, ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      packages = removeAttrs (den.lib.nh.denPackages { fromFlake = true; } pkgs) [ "glacier" ];
    };
}
