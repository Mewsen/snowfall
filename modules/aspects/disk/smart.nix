{
  den.aspects.disk.smart.nixos =
    { pkgs, ... }:
    {
      services.smartd = {
        enable = true;
        notifications.systembus-notify.enable = true;
      };

      environment.systemPackages = [
        pkgs.smartmontools
      ];
    };
}
