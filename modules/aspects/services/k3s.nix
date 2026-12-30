{ den, ... }:
{
  den.aspects.services.k3s = { host, ... }: {
    nixos =
      {
        lib,
        pkgs,
        ...
      }:
      let
        k3sDataDir = "/var/lib/rancher/k3s";

        podCIDR = "10.42.0.0/16";
        serviceCIDR = "10.43.0.0/16";
        # Contains hetzner metadata endpoint
        linkLocalCIDR = "169.254.0.0/16";
        # Kubernetes uses the first service IP for its API.
        apiAddress = "10.43.0.1";

        admission = (pkgs.formats.json { }).generate "admission.json" {
          apiVersion = "apiserver.config.k8s.io/v1";
          kind = "AdmissionConfiguration";
          plugins = [
            {
              name = "PodSecurity";
              configuration = {
                apiVersion = "pod-security.admission.config.k8s.io/v1";
                kind = "PodSecurityConfiguration";
                defaults = {
                  enforce = "baseline";
                  enforce-version = "latest";
                };
                exemptions.namespaces = [ "kube-system" ];
              };
            }
          ];
        };
      in
      lib.mkMerge [
        {
          services.k3s = {
            enable = true;
            disable = [
              "metrics-server"
              "servicelb"
              "traefik"
            ];
            extraFlags = [
              "--data-dir=${k3sDataDir}"
              "--cluster-cidr=${podCIDR}"
              "--service-cidr=${serviceCIDR}"
              "--kube-apiserver-arg=admission-control-config-file=${admission}"
              "--kube-apiserver-arg=enable-admission-plugins=NodeRestriction,DenyServiceExternalIPs"
              # Node ports bypass the firewall, so they only listen on this host, where Pangolin reaches them.
              "--kube-proxy-arg=nodeport-addresses=127.0.0.0/8"
            ];
            extraKubeletConfig = {
              podPidsLimit = 1024;
              systemReserved = {
                cpu = "500m";
                memory = "2560Mi";
              };
            };
          };

          systemd.services.k3s.serviceConfig = {
            StateDirectory = "${lib.removePrefix "/var/lib/" k3sDataDir}/storage";
            StateDirectoryMode = "0700";
            StateDirectoryQuota = "5G";
          };

          networking = {
            dhcpcd.denyInterfaces = [
              "cni0"
              "flannel*"
              "veth*"
            ];
            firewall.interfaces.cni0.allowedTCPPorts = [ 6443 ];

            nftables.tables.k3s-isolation = {
              family = "inet";
              content = ''
                chain prerouting {
                  type filter hook prerouting priority mangle; policy accept;

                  iifname != "cni0" ip daddr { ${podCIDR}, ${serviceCIDR} } drop
                  iifname "cni0" ip daddr ${linkLocalCIDR} drop
                }

                chain input {
                  type filter hook input priority mangle; policy accept;

                  iifname "cni0" meta nfproto ipv4 ct state new ct original ip daddr != ${apiAddress} drop
                  iifname "cni0" meta nfproto ipv6 drop
                }
              '';
            };
          };
        }

        (lib.mkIf (host.hasAspect den.aspects.services.backup) {
          services.restic.backups.snowfall.paths = [
            "/var/lib/k3s-backup/state.db"
            "${k3sDataDir}/server/token"
            "${k3sDataDir}/storage"
          ];

          systemd.services.restic-backups-snowfall = {
            requires = [ "k3s-backup.service" ];
            after = [ "k3s-backup.service" ];
          };

          systemd.services.k3s-backup = {
            after = [ "k3s.service" ];
            path = [ pkgs.sqlite ];
            script = ''
              test -s ${k3sDataDir}/server/token
              test -s ${k3sDataDir}/server/db/state.db
              rm -f state.db.new
              sqlite3 -readonly ${k3sDataDir}/server/db/state.db ".timeout 30000" ".backup state.db.new"
              [ "$(sqlite3 -readonly state.db.new 'PRAGMA integrity_check')" = ok ] || { echo "SQLite integrity check failed. Keeping the last good export." >&2; exit 1; }
              mv state.db.new state.db
            '';
            serviceConfig = {
              Type = "oneshot";
              StateDirectory = "k3s-backup";
              StateDirectoryMode = "0700";
              UMask = "0077";
              ProtectSystem = "strict";
              ProtectHome = true;
              PrivateNetwork = true;
              PrivateTmp = true;
              NoNewPrivileges = true;
              WorkingDirectory = "/var/lib/k3s-backup";
              Slice = "system-backup.slice";
            };
          };
        })
      ];
  };
}
