{ den, ... }:
{
  den.aspects.services.pangolin = {
    includes = with den.aspects; [
      core.unfree
      services.backup
      services.sshd
    ];

    nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        inherit (lib) mkOption types;
        acme = "${config.services.pangolin.dataDir}/config/letsencrypt/acme.json";
        acmeCopy = "/run/pangolin-certificates/acme.json";
        database = "${config.services.pangolin.dataDir}/config/db/db.sqlite";
        plugins = pkgs.linkFarm "traefik-plugins" {
          "plugins-local/src/github.com/fosrl/badger" = pkgs.fetchFromGitHub {
            owner = "fosrl";
            repo = "badger";
            tag = "v1.8.0";
            hash = "sha256-EOTti6Ais9RUnBVK35cysHPONR30oVR6fd3rDlYW1GI=";
          };
        };
      in
      {
        options.snowfall.pangolin = {
          baseDomain = mkOption { type = types.str; };
          address = mkOption { type = types.str; };
          adminAddress = mkOption { type = types.str; };
          connector = {
            enable = lib.mkEnableOption "the connector for private resources on this host";
          };
          privateResources = mkOption {
            type = types.attrsOf (
              types.submodule {
                options = {
                  alias = mkOption { type = types.str; };
                  port = mkOption { type = types.port; };
                  roles = mkOption {
                    type = types.listOf types.str;
                    default = [ ];
                  };
                };
              }
            );
            default = { };
          };
          publicResources = mkOption {
            type = types.attrsOf (
              types.submodule {
                options = {
                  domain = mkOption { type = types.str; };
                  port = mkOption { type = types.port; };
                };
              }
            );
            default = { };
          };
        };

        config = {
          snowfall.backup.paths = [ "/var/lib/pangolin-backup" ];
          assertions = [
            {
              assertion = config.security.acme.acceptTerms;
              message = "Pangolin gets its certificate from Let's Encrypt. Read the terms, then set security.acme.acceptTerms and security.acme.defaults.email.";
            }
          ];

          services = {
            pangolin = {
              enable = true;
              package = pkgs.fosrl-pangolin.override { edition = "enterprise"; };
              baseDomain = config.snowfall.pangolin.baseDomain;
              environmentFile = config.sops.templates."pangolin.env".path;
              openFirewall = true;
              settings = {
                acme.acme_json_path = acmeCopy;
                app.log_failed_attempts = true;
                flags.disable_user_create_org = true;
              };
            };

            traefik.staticConfigOptions = {
              accessLog = {
                format = "json";
                filters.statusCodes = [ "400-599" ];
              };
              experimental = lib.mkForce {
                localPlugins.badger.moduleName = "github.com/fosrl/badger";
              };
            };

            newt = lib.mkIf config.snowfall.pangolin.connector.enable {
              enable = true;
              settings = {
                disable-ssh = true;
                endpoint = "https://${config.services.pangolin.dashboardDomain}";
              };
              environmentFile = config.sops.templates."newt.env".path;
              blueprint = {
                private-resources = lib.mapAttrs (name: resource: {
                  inherit name;
                  mode = "host";
                  destination =
                    if resource.roles == [ ] then
                      config.snowfall.pangolin.adminAddress
                    else
                      config.snowfall.pangolin.address;
                  inherit (resource) alias roles;
                  tcp-ports = toString resource.port;
                  udp-ports = "";
                  disable-icmp = true;
                }) config.snowfall.pangolin.privateResources;
                public-resources = lib.mapAttrs (name: resource: {
                  inherit name;
                  protocol = "http";
                  full-domain = resource.domain;
                  auth.sso-enabled = false;
                  targets = [
                    {
                      hostname = "127.0.0.1";
                      method = "http";
                      inherit (resource) port;
                      healthcheck = {
                        hostname = "127.0.0.1";
                        scheme = "http";
                        method = "GET";
                        inherit (resource) port;
                      };
                    }
                  ];
                }) config.snowfall.pangolin.publicResources;
              };
            };

            openssh.openFirewall = !config.snowfall.pangolin.connector.enable;
          };

          networking = {
            dhcpcd.denyInterfaces = [ "wg0" ];
            interfaces.lo.ipv4.addresses = [
              {
                address = config.snowfall.pangolin.address;
                prefixLength = 32;
              }
              {
                address = config.snowfall.pangolin.adminAddress;
                prefixLength = 32;
              }
            ];
          };

          systemd = {
            services.restic-backups-snowfall = lib.mkIf config.snowfall.backup.enable {
              requires = [ "pangolin-backup.service" ];
              after = [ "pangolin-backup.service" ];
            };
            tmpfiles.settings.pangolin-backup."/var/lib/pangolin-backup".d = {
              user = "pangolin";
              group = "fossorial";
              mode = "0700";
            };
            paths.pangolin-certificates = {
              wantedBy = [ "multi-user.target" ];
              pathConfig.PathChanged = acme;
            };
            services = {
              pangolin-certificates = {
                wantedBy = [ "multi-user.target" ];
                unitConfig.ConditionPathExists = acme;
                script = "install -m 640 ${acme} ${acmeCopy}";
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
              newt = lib.mkIf config.snowfall.pangolin.connector.enable {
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
              traefik = {
                stopIfChanged = false;
                serviceConfig = {
                  Slice = "system-pangolin.slice";
                  WorkingDirectory = lib.mkForce plugins;
                };
              };
              pangolin-backup = {
                after = [ "pangolin.service" ];
                path = [ pkgs.sqlite ];
                script = ''
                  umask 077
                  rm -f /var/lib/pangolin-backup/db.sqlite.new
                  sqlite3 ${database} ".timeout 30000" ".backup /var/lib/pangolin-backup/db.sqlite.new"
                  [ "$(sqlite3 /var/lib/pangolin-backup/db.sqlite.new 'PRAGMA integrity_check')" = ok ] || { echo "Pangolin's database is damaged. The last good copy stays." >&2; exit 1; }
                  mv /var/lib/pangolin-backup/db.sqlite.new /var/lib/pangolin-backup/db.sqlite
                '';
                serviceConfig = {
                  Type = "oneshot";
                  User = "pangolin";
                  Group = "fossorial";
                  Slice = "system-pangolin.slice";
                };
              };
            };
          };
        };
      };
  };
}
