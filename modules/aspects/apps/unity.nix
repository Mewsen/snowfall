{
  den.aspects.apps.unity.homeManager =
    { pkgs, ... }:
    {
      home.packages = [
        pkgs.alcom
        pkgs.unityhub
      ];
    };
}
