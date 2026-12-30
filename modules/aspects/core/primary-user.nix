{ den, ... }:
{
  den.aspects.core.primary-user = {
    includes = [
      den.batteries.primary-user

      (
        { user, ... }:
        {
          provides.to-hosts.nixos.virtualisation.vmVariant =
            { config, lib, ... }:
            lib.mkMerge [
              { services.getty.autologinUser = user.userName; }

              (lib.mkIf config.services.graphical-desktop.enable {
                services.displayManager.autoLogin.user = user.userName;
              })
            ];
        }
      )
    ];
  };
}
