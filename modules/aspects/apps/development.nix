{
  den.aspects.apps.development.homeManager =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        act
        android-tools
        cloc
        hugo
        nodejs
        pnpm
        python3
        universal-ctags
        zig
      ];
    };
}
