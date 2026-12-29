{ den, ... }:
let
  mkLink =
    {
      name,
      vendor,
      address,
    }:
    {
      includes = [ den.aspects.network.thunderbolt ];

      nixos = {
        services.udev.extraRules = ''
          ACTION=="add", SUBSYSTEM=="net", KERNEL=="thunderbolt*", ATTRS{vendor_name}=="${vendor}", NAME="${name}"
        '';

        networking.networkmanager.ensureProfiles.profiles.${name} = {
          connection = {
            id = name;
            type = "ethernet";
            interface-name = name;
          };
          ipv4 = {
            method = "manual";
            addresses = "${address}/24";
            never-default = true;
          };
          ipv6.method = "link-local";
        };
      };
    };
in
{
  den.aspects.network.thunderbolt = {
    nixos = {
      services.hardware.bolt.enable = true;
      networking.networkmanager.settings.main.no-auto-default = "interface-name:tb-*";
    };

    to-mac = mkLink {
      name = "tb-mac";
      vendor = "Apple Inc.";
      address = "10.255.255.1";
    };

    to-laptop = mkLink {
      name = "tb-laptop";
      vendor = "Linux";
      address = "10.255.254.1";
    };

    to-desktop = mkLink {
      name = "tb-desktop";
      vendor = "Linux";
      address = "10.255.254.2";
    };
  };
}
