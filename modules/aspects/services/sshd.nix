{ lib, ... }:
{
  den.aspects.services.sshd.nixos = {
    services.openssh = {
      enable = true;
      openFirewall = lib.mkDefault true;

      settings = {
        PermitRootLogin = "no";
        PubkeyAuthentication = true;
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
      };
    };
  };
}
