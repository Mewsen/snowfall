{
  aspectUsage,
  den,
  lib,
  ...
}:
{
  _module.args.aspectUsage = rec {
    devices = lib.concatMap lib.attrValues (lib.attrValues den.hosts ++ lib.attrValues den.homes);
    classes = [
      "homeManager"
      "nixos"
    ];
    children =
      aspect:
      lib.filterAttrs (_: child: lib.isAttrs child && child ? __aspectChain) (
        removeAttrs aspect ([ "provides" ] ++ classes)
      );
    isGroup =
      aspect:
      children aspect != { }
      && lib.intersectLists classes (lib.attrNames aspect) == [ ]
      && aspect.includes or [ ] == [ ];
    isUsed = aspect: lib.any (device: device.hasAspect aspect) devices;
    unusedIn =
      path: aspect:
      lib.optional (!isGroup aspect && !isUsed aspect) path
      ++ lib.concatLists (lib.mapAttrsToList (name: unusedIn "${path}.${name}") (children aspect));
    unused = lib.concatLists (
      lib.mapAttrsToList unusedIn (removeAttrs den.aspects [ "wsl-host-aspect" ])
    );
  };
  perSystem =
    { pkgs, system, ... }:
    {
      checks = lib.optionalAttrs (system == "x86_64-linux") {
        unused-aspects =
          lib.throwIf (aspectUsage.unused != [ ]) "No device uses: ${toString aspectUsage.unused}"
            (pkgs.runCommand "unused-aspects" { } "touch $out");
      };
    };
}
