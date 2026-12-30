{
  den.aspects.apps.ausweisapp.nixos = {
    programs.ausweisapp.enable = true;
    services.pcscd.enable = true;
  };
}
