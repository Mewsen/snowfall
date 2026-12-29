{
  den.aspects.core.nix.nixos = {
    nix = {
      settings = {
        experimental-features = [
          # keep-sorted start
          "flakes"
          "nix-command"
          # keep-sorted end
        ];

        allowed-users = [ "@wheel" ];
        auto-optimise-store = true;
      };

      gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 30d";
      };
    };
  };
}
