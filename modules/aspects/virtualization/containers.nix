{ den, lib, ... }:
{
  den.aspects.virtualization.containers = { host, ... }: {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [
          pkgs.docker-compose
          pkgs.k3d
          pkgs.kubectl
        ];

        environment.extraInit = ''
          if [ -z "$DOCKER_HOST" ] && [ -n "$XDG_RUNTIME_DIR" ]; then
            export DOCKER_HOST="unix://$XDG_RUNTIME_DIR/podman/podman.sock"
            export DOCKER_SOCK="$XDG_RUNTIME_DIR/podman/podman.sock"
          fi
        '';

        systemd.services."user@".serviceConfig.Delegate = "cpu cpuset io memory pids";

        virtualisation.podman = {
          enable = true;
          dockerCompat = true;
        };
      };

    provides.to-users = { user, ... }: {
      provides.to-hosts.nixos =
        { config, ... }:
        let
          account = config.users.users.${user.userName};
        in
        {
          systemd.tmpfiles.rules = lib.optionals (host.hasAspect den.aspects.disk.btrfs-subvolumes) [
            "v ${account.home}/.local/share/containers :0700 ${account.name} ${account.group}"
          ];
        };
    };
  };
}
