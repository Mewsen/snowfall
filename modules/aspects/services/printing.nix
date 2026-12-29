{ den, ... }:
{
  den.aspects.services.printing = {
    includes = with den.aspects; [
      network.avahi
    ];

    nixos.services.printing = {
      enable = true;
      browsed.enable = false;
    };
  };
}
