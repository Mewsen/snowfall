{ den, ... }:
{
  den.aspects.services.glacier-commands = { host, ... }: {
    nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        status = pkgs.writeShellApplication {
          name = "glacier-status";
          bashOptions = [ "nounset" ];
          text = ''
            echo "Failed services:"
            systemctl list-units --failed --plain --no-legend
            echo "Disk and memory:"
            df -h /
            free -h
            echo "Pangolin:"
            curl -sSf -m 20 -o /dev/null https://${config.services.pangolin.dashboardDomain}/api/v1/ && echo answers
            ${lib.optionalString (host.hasAspect den.aspects.services.backup) ''
              echo "Latest backup:"
              restic-snowfall snapshots --no-lock --latest 1
            ''}
            echo "Kubernetes:"
            k3s kubectl get nodes,pods -A
          '';
        };
      in
      {
        environment.systemPackages = [ status ];
      };
  };
}
