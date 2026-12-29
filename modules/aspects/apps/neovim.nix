{
  den.aspects.apps.neovim.homeManager =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        docker-compose-language-service
        dockerfile-language-server
        ltex-ls-plus
        lua-language-server
        neocmakelsp
        nil
        pyright
        sqls
        templ
        css-variables-language-server
        vscode-langservers-extracted
        zls

        gotools
        stylua
      ];
    };
}
