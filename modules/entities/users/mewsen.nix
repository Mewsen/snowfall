{ den, lib, ... }:
{
  den.aspects.mewsen = {
    includes = [
      den.batteries.define-user
      den.aspects.core.primary-user
      (den.batteries.user-shell "bash")
    ];

    provides.to-hosts.nixos.users.users.mewsen.openssh.authorizedKeys.keys = [
      # avalanche
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAE4PYjXDcimuaRWoXLXeaVaW8l0vsIQ2fobmHCPuBt6 michael@tews.dev"
    ];

    homeManager.programs.bash.enable = lib.mkForce false;
  };
}
