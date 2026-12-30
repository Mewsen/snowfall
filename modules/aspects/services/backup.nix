{
  den.aspects.services.backup = {
    nixos =
      {
        config,
        lib,
        ...
      }:
      {
        options.snowfall.backup = {
          enable = lib.mkEnableOption "daily encrypted Restic backups";

          paths = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [ ];
          };
        };

        config = lib.mkIf config.snowfall.backup.enable {
          programs.ssh.extraConfig = ''
            Host storagebox
              HostName u762914-sub1.your-storagebox.de
              User u762914-sub1
              Port 23
              IdentityFile ${config.sops.secrets.storagebox_key.path}
              IdentitiesOnly yes
              StrictHostKeyChecking yes
          '';

          programs.ssh.knownHosts.storagebox = {
            hostNames = [ "[u762914-sub1.your-storagebox.de]:23" ];
            publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIICf9svRenC/PLKIL9nk6K/pxQgoiFC41wTNvoIncOxs";
          };

          systemd.services.restic-backups-snowfall = {
            requires = [ "pangolin-backup.service" ];
            after = [ "pangolin-backup.service" ];
            environment.RESTIC_PROGRESS_FPS = "0.1";
            serviceConfig.Slice = "system-backup.slice";
          };

          services.restic.backups.snowfall = {
            paths = config.snowfall.backup.paths;
            passwordFile = config.sops.secrets.restic_password.path;
            repository = "sftp:storagebox:restic";
            initialize = true;
            backupPrepareCommand = "${lib.getExe config.services.restic.backups.snowfall.package} unlock || true";
            pruneOpts = [
              "--keep-daily 7"
              "--keep-weekly 5"
              "--keep-monthly 12"
              "--keep-tag final"
            ];
            runCheck = true;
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
