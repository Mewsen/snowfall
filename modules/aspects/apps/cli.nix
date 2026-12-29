{
  den.aspects.apps.cli.homeManager =
    { lib, pkgs, ... }:
    {
      home.packages =
        with pkgs;
        [
          age
          fd
          gnupg
          keychain
          tealdeer
          tmux
          trash-cli
          xdg-ninja
        ]
        ++ lib.optionals stdenv.hostPlatform.isLinux [
          pinentry-qt
          wl-clipboard
        ]
        ++ lib.optionals stdenv.hostPlatform.isDarwin [ pinentry_mac ];
    };
}
