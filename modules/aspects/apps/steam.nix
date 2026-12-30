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
        lib.mkIf (host.hasAspect den.aspects.disk.btrfs-subvolumes) {
          systemd.tmpfiles.rules = [
            "v ${account.home}/.local/share/Steam :0755 ${account.name} ${account.group}"
          ];
        };
    };
  };
}
