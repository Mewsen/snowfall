{ inputs, ... }:
{
  flake.packages.x86_64-linux = {
    vm-avalanche = inputs.self.nixosConfigurations.avalanche.config.system.build.vm;
    vm-flurry = inputs.self.nixosConfigurations.flurry.config.system.build.vm;
  };
}
