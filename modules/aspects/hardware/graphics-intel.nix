{
  den.aspects.hardware.graphics.intel = {
    nixos =
      { pkgs, ... }:
      {
        hardware.graphics.extraPackages = [
          pkgs.intel-media-driver
        ];
      };
  };
}
