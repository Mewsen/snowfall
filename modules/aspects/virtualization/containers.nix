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

        systemd.tmpfiles.rules = lib.optional (host.hasAspect den.aspects.disk.btrfs-subvolumes) "v /home/mewsen/.local/share/containers :0700 mewsen users";
      };
  };
}
