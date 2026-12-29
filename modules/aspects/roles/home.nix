{ den, ... }:
{
  den.aspects.roles.home = {
    includes = with den.aspects.apps; [
      cli
      dotfiles
    ];

    homeManager =
      { pkgs, ... }:
      {
        programs.home-manager.enable = true;

        home.packages = with pkgs; [
          # keep-sorted start
          git
          htop
          jq
          neovim
          ripgrep
          tree
          wget
          # keep-sorted end
        ];
      };
  };
}
