{ den, ... }:
{
  den.aspects.services.git = {
    includes = with den.aspects; [ services.pangolin ];

    nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        gitShell = pkgs.writeShellApplication {
          name = "git-account-shell";
          runtimeInputs = [ pkgs.git ];
          text = ''
            if [[ ''${2-} =~ ^create\ ([A-Za-z0-9_][A-Za-z0-9._-]*)$ ]]; then
              exec git init --bare --initial-branch=master "''${BASH_REMATCH[1]%.git}.git"
            fi
            exec git-shell "$@"
          '';
        };
      in
      {
        snowfall.pangolin.privateResources.git = {
          alias = "git.axi.lat";
          port = 22;
          roles = [ "Member" ];
        };

        users.groups.git = { };
        users.users.git = {
          isSystemUser = true;
          group = "git";
          home = "/var/lib/git/shared";
          shell = lib.getExe gitShell;
          openssh.authorizedKeys.keys = config.users.users.mewsen.openssh.authorizedKeys.keys;
        };

        programs.git.enable = true;

        services.openssh.extraConfig = ''
          Match Group git
            DisableForwarding yes
            PermitTTY no
        '';

        systemd.services.git-repositories = {
          wantedBy = [ "multi-user.target" ];
          script = ''
            install -d -m 700 /var/lib/git/shared
            for repository in /var/lib/git/*.git; do
              [ ! -e "$repository" ] || mv -T "$repository" "/var/lib/git/shared/''${repository##*/}"
            done
            chown -R git:git /var/lib/git/shared
          '';
          preStop = "chmod 700 /var/lib/git";
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            StateDirectory = "git";
            StateDirectoryQuota = "15G";
          };
        };

        snowfall.backup.paths = [ "/var/lib/git/shared" ];

      };
  };
}
