{
  den.aspects.apps.appimage = {
    nixos = {
      programs.appimage = {
        enable = true;
        binfmt = true;
      };
    };

    provides.to-users.homeManager =
      { pkgs, ... }:
      {
        home.packages = [ pkgs.gearlever ];
      };
  };
}
