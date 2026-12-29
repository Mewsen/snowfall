{ den, lib, ... }:
{
  den.default = {
    includes = with den.aspects; [ roles.default ];

    nixos = {
      system.stateVersion = lib.mkDefault "25.11";
      home-manager.useGlobalPkgs = true;
    };
    homeManager.home.stateVersion = lib.mkDefault "25.11";
  };
}
