{
  den.aspects.apps.dotfiles.homeManager =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        stow
        yadm
      ];
    };
}
