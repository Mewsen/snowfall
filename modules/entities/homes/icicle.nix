{ den, ... }:
{
  den.homes.aarch64-darwin."mewsen@icicle" = { };

  den.aspects."mewsen@icicle".includes = with den.aspects; [
    # keep-sorted start
    apps.development
    apps.emacs
    apps.neovim
    roles.home
    # keep-sorted end
  ];
}
