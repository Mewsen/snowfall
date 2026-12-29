{
  perSystem =
    { pkgs, ... }:
    {
      devShells.default = pkgs.mkShell {
        packages = with pkgs; [
          # keep-sorted start
          age
          deadnix
          keep-sorted
          nixd
          nixfmt
          sops
          ssh-to-age
          statix
          # keep-sorted end
        ];
        shellHook = pkgs.lib.optionalString pkgs.stdenv.hostPlatform.isLinux ''
          if [[ -z "''${SOPS_AGE_KEY_CMD:-}" && -n "''${DISPLAY:-}''${WAYLAND_DISPLAY:-}" ]]; then
            export SOPS_AGE_KEY_CMD='${pkgs.kdePackages.kdialog}/bin/kdialog --password "Paste your Snowfall age private key"'
          fi
        '';
      };
    };
}
