{ den, ... }:
{
  den.aspects.roles.default = {
    includes = with den.aspects; [
      # keep-sorted start
      core.console
      core.locale
      core.nix
      core.packages
      core.sudo
      # keep-sorted end
    ];
  };
}
