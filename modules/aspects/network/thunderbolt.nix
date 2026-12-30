let
  link =
    name: vendor: address:
    { config, lib, ... }:
    lib.mkMerge [
      {
        services.hardware.bolt.enable = true;
        services.udev.extraRules = ''
          ACTION=="add", SUBSYSTEM=="net", KERNEL=="thunderbolt*", ATTRS{vendor_name}=="${vendor}", NAME="${name}"
        '';
      }

      (lib.mkIf config.networking.networkmanager.enable {
        networking.networkmanager.settings.main.no-auto-default = "interface-name:tb-*";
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
      })
    ];
in
{
  den.aspects.network.thunderbolt = {
    to-mac.nixos = link "tb-mac" "Apple Inc." "10.255.255.1";
    to-laptop.nixos = link "tb-laptop" "Linux" "10.255.254.1";
    to-desktop.nixos = link "tb-desktop" "Linux" "10.255.254.2";
  };
}
