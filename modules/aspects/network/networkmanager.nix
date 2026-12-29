{ den, ... }:
{
  den.aspects.network.networkmanager = {
    includes = with den.aspects; [ network.resolved ];

    nixos.boot.extraModprobeConfig = "options cfg80211 ieee80211_regdom=DE";

    nixos.networking.networkmanager = {
      enable = true;
      dns = "systemd-resolved";
    };

    stable-ssid.nixos.networking.networkmanager.wifi = {
      macAddress = "stable-ssid";
    };
  };
}
