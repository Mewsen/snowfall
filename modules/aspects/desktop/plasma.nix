{
  den.aspects.desktop.plasma.nixos =
    { pkgs, ... }:
    {
      programs = {
        git = {
          package = pkgs.gitFull;
          config.credential.helper = "libsecret";
        };
        kdeconnect.enable = true;
        partition-manager.enable = true;
      };

      services = {
        desktopManager.plasma6.enable = true;
        displayManager.plasma-login-manager.enable = true;
      };

      environment.systemPackages = with pkgs.kdePackages; [
        kfind
        kget
        krdc
        ksshaskpass
        yakuake
        pkgs.budslink
        (pkgs.callPackage ../../../packages/budslink-companion.nix { })
      ];

      fonts.packages = with pkgs; [
        dejavu_fonts
        liberation_ttf
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
      ];
    };
}
