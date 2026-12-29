{ den, ... }:
{
  den.aspects.core.primary-user = {
    includes = [
      den.batteries.primary-user

      (
        { user, ... }:
        {
          provides.to-hosts.nixos.virtualisation.vmVariant = {
            services.displayManager.autoLogin.user = user.userName;
            services.getty.autologinUser = user.userName;
          };
        }
      )
    ];
  };
}
