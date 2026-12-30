{
  den.aspects.disk.btrfs-subvolumes.provides.to-users = { user, ... }: {
    provides.to-hosts.nixos =
      { config, ... }:
      let
        account = config.users.users.${user.userName};
      in
      {
        systemd.tmpfiles.rules = [
          "v ${account.home}/.cache :0700 ${account.name} ${account.group}"
          "d ${account.home}/.local :0755 ${account.name} ${account.group}"
          "d ${account.home}/.local/share :0755 ${account.name} ${account.group}"
        ];
      };
  };
}
