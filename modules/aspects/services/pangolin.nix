{ den, ... }:
{
  den.aspects.services.pangolin = { host, ... }: {
    includes = with den.aspects; [
      core.unfree
      services.sshd
    ];

    nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      lib.mkMerge [
        {
          sops = {
            secrets = {
              server_secret = { };
              newt_id = { };
              newt_secret = { };
            };
            templates."pangolin.env" = {
              content = "SERVER_SECRET=${config.sops.placeholder.server_secret}\n";
              restartUnits = [ "pangolin.service" ];
            };
            templates."newt.env" = {
              content = ''
                NEWT_ID=${config.sops.placeholder.newt_id}
                NEWT_SECRET=${config.sops.placeholder.newt_secret}
              '';
              restartUnits = [ "newt.service" ];
            };
          };

          services = {
            pangolin = {
              enable = true;
              package = pkgs.fosrl-pangolin.override { edition = "enterprise"; };
              environmentFile = config.sops.templates."pangolin.env".path;
              openFirewall = true;
              settings = {
                acme.acme_json_path = "/run/pangolin-certificates/acme.json";
                app.log_failed_attempts = true;
                flags.disable_user_create_org = true;
              };
            };

            newt = {
              enable = true;
              settings = {
                disable-ssh = true;
                endpoint = "https://${config.services.pangolin.dashboardDomain}";
              };
              environmentFile = config.sops.templates."newt.env".path;
              blueprint.private-resources.ssh = {
                name = "ssh";
                mode = "host";
                destination = "10.77.0.1";
                alias = "glacier.${config.services.pangolin.baseDomain}";
                roles = [ "Member" ];
                tcp-ports = "22";
                udp-ports = "";
                disable-icmp = true;
              };
            };
          };

          networking = {
            dhcpcd.denyInterfaces = [ "wg0" ];
            interfaces.lo.ipv4.addresses = [
              {
                address = "10.77.0.1";
                prefixLength = 32;
              }
            ];
          };

          # Pin Badger for better reproducibility, else pangolin would download traefik at startup.
          services.traefik.staticConfigOptions = {
            experimental = lib.mkForce {
              localPlugins.badger.moduleName = "github.com/fosrl/badger";
            };
          };
          systemd.services.traefik = {
            stopIfChanged = false;
            serviceConfig = {
              Slice = "system-pangolin.slice";
              WorkingDirectory = lib.mkForce (
                pkgs.linkFarm "traefik-plugins" {
                  "plugins-local/src/github.com/fosrl/badger" = pkgs.fetchFromGitHub {
                    owner = "fosrl";
                    repo = "badger";
                    tag = "v1.8.0";
                    hash = "sha256-EOTti6Ais9RUnBVK35cysHPONR30oVR6fd3rDlYW1GI=";
                  };
                }
              );
            };
          };

          systemd = {
            paths.pangolin-certificates = {
              wantedBy = [ "multi-user.target" ];
              pathConfig.PathChanged = "${config.services.pangolin.dataDir}/config/letsencrypt/acme.json";
            };
            services = {
              pangolin-certificates = {
                wantedBy = [ "multi-user.target" ];
                unitConfig.ConditionPathExists = "${config.services.pangolin.dataDir}/config/letsencrypt/acme.json";
                script = "install -m 640 ${config.services.pangolin.dataDir}/config/letsencrypt/acme.json /run/pangolin-certificates/acme.json";
                serviceConfig = {
                  Type = "oneshot";
                  User = "traefik";
                  Group = "fossorial";
                  RuntimeDirectory = "pangolin-certificates";
                  RuntimeDirectoryMode = "0750";
                  RuntimeDirectoryPreserve = true;
                  Slice = "system-pangolin.slice";
                };
              };
              gerbil = {
                after = [ "dhcpcd.service" ];
                serviceConfig = {
                  ExecStartPre = "-+${lib.getExe' pkgs.iproute2 "ip"} link delete wg0";
                  Slice = "system-pangolin.slice";
                };
              };
              newt = {
                # Pangolin issues these credentials when the first site is created.
                unitConfig.ConditionFileNotEmpty = [
                  config.sops.secrets.newt_id.path
                  config.sops.secrets.newt_secret.path
                ];
                stopIfChanged = false;
                serviceConfig.Slice = "system-pangolin.slice";
              };
              pangolin.serviceConfig = {
                Slice = "system-pangolin.slice";
                StateDirectory = "pangolin";
                StateDirectoryMode = "0770";
                StateDirectoryQuota = "2G";
              };
            };
          };
        }

        (lib.mkIf (host.hasAspect den.aspects.services.backup) {
          services.restic.backups.snowfall.paths = [
            "/var/lib/pangolin-backup/db.sqlite"
          ];

          systemd.services.restic-backups-snowfall = {
            requires = [ "pangolin-backup.service" ];
            after = [ "pangolin-backup.service" ];
          };

          systemd.services.pangolin-backup = {
            after = [ "pangolin.service" ];
            path = [ pkgs.sqlite ];
            script = ''
              test -s ${config.services.pangolin.dataDir}/config/db/db.sqlite
              rm -f db.sqlite.new
              sqlite3 -readonly ${config.services.pangolin.dataDir}/config/db/db.sqlite ".timeout 30000" ".backup db.sqlite.new"
              [ "$(sqlite3 -readonly db.sqlite.new 'PRAGMA integrity_check')" = ok ] || { echo "SQLite integrity check failed. Keeping the last good export." >&2; exit 1; }
              mv db.sqlite.new db.sqlite
            '';
            serviceConfig = {
              Type = "oneshot";
              User = "pangolin";
              Group = "fossorial";
              StateDirectory = "pangolin-backup";
              StateDirectoryMode = "0700";
              UMask = "0077";
              ProtectSystem = "strict";
              ProtectHome = true;
              PrivateNetwork = true;
              PrivateTmp = true;
              NoNewPrivileges = true;
              WorkingDirectory = "/var/lib/pangolin-backup";
              Slice = "system-pangolin.slice";
            };
          };
        })
      ];
  };
}
