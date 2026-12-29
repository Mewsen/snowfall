{
  den.aspects.network.avahi.nixos = {
    services = {
      avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;
      };
      resolved.settings.Resolve.MulticastDNS = false;
    };
  };
}
