{ den, ... }:
{
  den.aspects.network.avahi = { host, ... }: {
    nixos =
      { lib, ... }:
      lib.mkMerge [
        {
          services.avahi = {
            enable = true;
            nssmdns4 = true;
            openFirewall = true;
          };
        }

        (lib.mkIf (host.hasAspect den.aspects.network.resolved) {
          services.resolved.settings.Resolve.MulticastDNS = false;
        })
      ];
  };
}
