{ inputs, ... }:
{
  flake.checks = {
    x86_64-linux.home-snowdrift = inputs.self.homeConfigurations."deck@snowdrift".activationPackage;
    aarch64-linux.home-whiteout = inputs.self.homeConfigurations."steamos@whiteout".activationPackage;
    aarch64-darwin.home-icicle = inputs.self.homeConfigurations."mewsen@icicle".activationPackage;
  };

  perSystem =
    { self', ... }:
    {
      checks =
        removeAttrs self'.packages [
          "vm-avalanche"
          "vm-flurry"
        ]
        // {
          shell = self'.devShells.default;
        };
    };
}
