{
  den.aspects.hardware.graphics.amd = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.amdgpu_top ];
      };
  };
}
