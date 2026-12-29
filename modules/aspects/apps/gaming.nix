{
  den.aspects.apps.gaming = {
    nixos = {
      programs.gamescope.enable = true;
    };

    provides.to-users.homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          bottles
          lutris
          protonup-qt
          umu-launcher
          wineWow64Packages.stable
        ];
      };
  };
}
