{
  den.aspects.services.backup = {
    nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        cfg = config.snowfall.backup;
      in
      {
        options.snowfall.backup.enable = lib.mkEnableOption "daily encrypted Restic backups";

        config = lib.mkIf cfg.enable {
          environment.systemPackages = [ pkgs.rclone ];
          environment.etc."ssh/storagebox_known_hosts".text = ''
            [u762914-sub1.your-storagebox.de]:23 ecdsa-sha2-nistp521 AAAAE2VjZHNhLXNoYTItbmlzdHA1MjEAAAAIbmlzdHA1MjEAAACFBAGK0po6usux4Qv2d8zKZN1dDvbWjxKkGsx7XwFdSUCnF19Q8psHEUWR7C/LtSQ5crU/g+tQVRBtSgoUcE8T+FWp5wBxKvWG2X9gD+s9/4zRmDeSJR77W6gSA/+hpOZoSE+4KgNdnbYSNtbZH/dN74EG7GLb/gcIpbUUzPNXpfKl7mQitw==
            [u762914-sub1.your-storagebox.de]:23 ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIICf9svRenC/PLKIL9nk6K/pxQgoiFC41wTNvoIncOxs
            [u762914-sub1.your-storagebox.de]:23 ssh-rsa AAAAB3NzaC1yc2EAAAABIwAAAQEA5EB5p/5Hp3hGW1oHok+PIOH9Pbn7cnUiGmUEBrCVjnAw+HrKyN8bYVV0dIGllswYXwkG/+bgiBlE6IVIBAq+JwVWu1Sss3KarHY3OvFJUXZoZyRRg/Gc/+LRCE7lyKpwWQ70dbelGRyyJFH36eNv6ySXoUYtGkwlU5IVaHPApOxe4LHPZa/qhSRbPo2hwoh0orCtgejRebNtW5nlx00DNFgsvn8Svz2cIYLxsPVzKgUxs8Zxsxgn+Q/UvR7uq4AbAhyBMLxv7DjJ1pc7PJocuTno2Rw9uMZi1gkjbnmiOh6TTXIEWbnroyIhwc8555uto9melEUmWNQ+C+PwAK+MPw==
          '';

          systemd.services.restic-backups-snowfall = {
            requires = [ "pangolin-backup.service" ];
            after = [ "pangolin-backup.service" ];
            path = [ pkgs.rclone ];
            environment.RESTIC_PROGRESS_FPS = "0.1";
            serviceConfig.Slice = "system-backup.slice";
          };

          services.restic.backups.snowfall = {
            paths = [
              "/home"
              "/var/lib"
            ];
            passwordFile = config.sops.secrets.restic_password.path;
            rcloneConfigFile = pkgs.writeText "rclone.conf" ''
              [storagebox]
              type = sftp
              host = u762914-sub1.your-storagebox.de
              port = 23
              user = u762914-sub1
              key_file = ${config.sops.secrets.storagebox_key.path}
              known_hosts_file = /etc/ssh/storagebox_known_hosts
              disable_hashcheck = true
              shell_type = unix
              connections = 8
            '';
            repository = "rclone:storagebox:restic";
            initialize = true;
            backupPrepareCommand = "${lib.getExe config.services.restic.backups.snowfall.package} unlock || true";
            pruneOpts = [
              "--keep-daily 7"
              "--keep-weekly 5"
              "--keep-monthly 12"
              "--keep-tag final"
            ];
            runCheck = true;
            exclude = [
              "/home/*/.cache"
              "/var/lib/pangolin/config/db"
              "/var/lib/rancher/k3s/agent"
              "/var/lib/rancher/k3s/data"
              "/var/lib/rancher/k3s/server"
              "/var/lib/secrets"
              "/var/lib/sops-nix"
              "/var/cache/restic-backups-snowfall"
              # Left behind by removed services until someone deletes them.
              "/var/lib/docker"
              "/var/lib/gitlab/state"
              "/var/lib/grafana"
              "/var/lib/loki"
              "/var/lib/postgresql"
              "/var/lib/prometheus2"
            ];
            timerConfig = {
              OnCalendar = "*-*-* 01:30:00 UTC";
              Persistent = true;
              RandomizedDelaySec = "30m";
            };
          };
        };
      };
  };
}
