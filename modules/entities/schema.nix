{ lib, den, ... }:
{
  den.schema.user.classes = lib.mkDefault [ "homeManager" ];

  den.schema.host.includes = [ den.batteries.mutual-provider ];
}
