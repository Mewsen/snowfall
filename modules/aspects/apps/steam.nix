{ den, lib, ... }:
{
  den.aspects.apps.steam = { host, ... }: {
    nixos = {
      programs.steam.enable = true;
    };

    provides.to-users = { user, ... }: {
      provides.to-hosts.nixos =
        { config, ... }:
        let
          account = config.users.users.${user.userName};
        in
        {
          systemd.tmpfiles.rules = lib.optionals (host.hasAspect den.aspects.disk.btrfs-subvolumes) [
            "v ${account.home}/.local/share/Steam :0755 ${account.name} ${account.group}"
          ];
        };
    };
  };
}
