{
  den.aspects.services.glacier-commands.nixos =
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
          echo "Latest backup:"
          ${lib.optionalString config.snowfall.backup.enable "restic-snowfall snapshots --no-lock --latest 1"}
          echo "Kubernetes:"
          k3s kubectl get nodes,pods -A
        '';
      };
    in
    {
      environment.systemPackages = [ status ];
    };
}
