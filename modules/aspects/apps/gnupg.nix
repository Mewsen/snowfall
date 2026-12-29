{
  den.aspects.apps.gnupg.nixos =
    { pkgs, ... }:
    {
      programs.gnupg.agent = {
        enable = true;
        enableExtraSocket = true;
        pinentryPackage = pkgs.pinentry-qt;
      };
    };
}
