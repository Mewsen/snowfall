{
  den.aspects.apps.emacs.homeManager =
    { lib, pkgs, ... }:
    let
      emacsPackage = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.emacs else pkgs.emacs-pgtk;
      emacs = (pkgs.emacsPackagesFor emacsPackage).emacsWithPackages (epkgs: [
        epkgs.vterm
        (epkgs.treesit-grammars.with-grammars (
          grammars: with grammars; [
            tree-sitter-bash
            tree-sitter-c
            tree-sitter-c-sharp
            tree-sitter-cpp
            tree-sitter-css
            tree-sitter-go
            tree-sitter-gomod
            tree-sitter-html
            tree-sitter-java
            tree-sitter-javascript
            tree-sitter-json
            tree-sitter-nix
            tree-sitter-python
            tree-sitter-rust
            tree-sitter-tsx
            tree-sitter-typescript
          ]
        ))
      ]);
    in
    {
      home.packages = [
        emacs
      ]
      ++ (with pkgs; [
        bash-language-server
        clang-tools
        csharp-ls
        gopls
        jdt-language-server
        marksman
        nixd
        rust-analyzer
        texlab
        typescript-language-server

        black
        cargo
        csharpier
        go
        google-java-format
        nixfmt
        prettier
        rustc
        rustfmt
        shfmt
        typescript
        (texlive.withPackages (ps: [
          ps.biber
          ps.latexindent
        ]))

        (aspellWithDicts (dicts: [
          dicts.en
          dicts.de
        ]))
        cmake
        direnv
        gnumake
        pkg-config
      ])
      ++ lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.gcc;
    };
}
