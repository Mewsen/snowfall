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
        remove = ''
          iptables -t mangle -D PREROUTING ! -i cni0 -d 10.42.0.0/15 -j DROP 2>/dev/null || true
          iptables -t mangle -D PREROUTING -i cni0 -d 169.254.0.0/16 -j DROP 2>/dev/null || true
          iptables -t mangle -D INPUT -i cni0 -m conntrack --ctstate NEW ! --ctorigdst 10.43.0.1 -j DROP 2>/dev/null || true
          ip6tables -t mangle -D INPUT -i cni0 -j DROP 2>/dev/null || true
        '';
        # Refuses pods that could take over the host, such as privileged ones or ones that mount its folders.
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
      {
        services.k3s = {
          enable = true;
          # Pangolin has ports 80 and 443.
          disable = [
            "metrics-server"
            "servicelb"
            "traefik"
          ];
          extraFlags = [
            "--kube-apiserver-arg=admission-control-config-file=${admission}"
            "--kube-apiserver-arg=enable-admission-plugins=NodeRestriction,DenyServiceExternalIPs"
            # Node ports bypass the firewall, so they only listen on this host, where Pangolin reaches them.
            "--kube-proxy-arg=nodeport-addresses=127.0.0.0/8"
          ];
          # Pods share what is left of the memory.
          extraKubeletConfig = {
            podPidsLimit = 1024;
            systemReserved = {
              cpu = "500m";
              memory = "2560Mi";
            };
          };
        };

        systemd.services.k3s.serviceConfig = {
          StateDirectory = "rancher/k3s/storage";
          StateDirectoryMode = "0700";
          StateDirectoryQuota = "5G";
        };

        networking = {
          dhcpcd.denyInterfaces = [
            "cni0"
            "flannel*"
            "veth*"
          ];
          firewall = {
            interfaces.cni0.allowedTCPPorts = [ 6443 ];
            extraCommands = remove + ''
              iptables -t mangle -A PREROUTING ! -i cni0 -d 10.42.0.0/15 -j DROP
              iptables -t mangle -A PREROUTING -i cni0 -d 169.254.0.0/16 -j DROP
              iptables -t mangle -A INPUT -i cni0 -m conntrack --ctstate NEW ! --ctorigdst 10.43.0.1 -j DROP
              ip6tables -t mangle -A INPUT -i cni0 -j DROP
            '';
            extraStopCommands = remove;
          };
        };

        services.restic.backups.snowfall = lib.mkIf (host.hasAspect den.aspects.services.backup) {
          paths = [ "/var/lib/rancher/k3s/storage" ];
        };

      };
  };
}
