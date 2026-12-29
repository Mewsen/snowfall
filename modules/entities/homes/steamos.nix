{ den, ... }:
{
  den.homes = {
    x86_64-linux."deck@snowdrift" = { };
    aarch64-linux."steamos@whiteout" = { };
  };

  den.aspects = {
    roles.steamos = {
      includes = [
        den.batteries.define-user
        den.aspects.roles.home
      ];

      homeManager.targets.genericLinux = {
        enable = true;
        gpu.enable = false;
      };
    };

    "deck@snowdrift".includes = [ den.aspects.roles.steamos ];

    "steamos@whiteout".includes = [
      den.aspects.roles.steamos
      den.aspects.apps.vr.client
    ];
  };
}
