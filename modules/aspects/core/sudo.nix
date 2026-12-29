{
  den.aspects.core.sudo.nixos = {
    security.sudo = {
      execWheelOnly = true;

      extraConfig = ''
        Defaults timestamp_timeout=5
        Defaults passwd_tries=3
      '';
    };
  };
}
