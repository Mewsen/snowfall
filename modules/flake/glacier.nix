{ self, ... }:
{
  perSystem = { pkgs, ... }: {
    packages = {
      check-leaks = pkgs.writeShellApplication {
        name = "check-leaks";
        runtimeInputs = [ pkgs.gitleaks ];
        text = "exec gitleaks dir --redact --no-banner .";
      };
      glacier-download = pkgs.writeShellApplication {
        name = "glacier-download";
        runtimeInputs = with pkgs; [
          jq
          openssh
          restic
          sops
        ];
        text = with self.nixosConfigurations.glacier.config; ''
          [[ $# == 1 && ! -e $1 ]] || { echo "Usage: nix run .#glacier-download -- NEW_DIRECTORY" >&2; exit 1; }
          umask 077
          tmp=$(mktemp -d)
          trap 'rm -rf -- "$tmp"' EXIT

          secrets=$(sops decrypt --output-type json secrets.yaml)
          jq -er .storagebox_key <<<"$secrets" > "$tmp/key"
          jq -er .restic_password <<<"$secrets" > "$tmp/password"

          cat > "$tmp/ssh_config" <<EOF
          UserKnownHostsFile "$tmp/known_hosts"
          GlobalKnownHostsFile /dev/null
          BatchMode yes
          ${builtins.replaceStrings [ sops.secrets.storagebox_key.path ] [ ''"$tmp/key"'' ]
            programs.ssh.extraConfig
          }
          EOF
          echo '${builtins.head programs.ssh.knownHosts.storagebox.hostNames} ${programs.ssh.knownHosts.storagebox.publicKey}' > "$tmp/known_hosts"

          mkdir -- "$1"
          restic -r ${services.restic.backups.snowfall.repository} -p "$tmp/password" \
            -o "sftp.args=-F '$tmp/ssh_config'" restore latest --target="$1" --verify
        '';
      };
      glacier-restore = pkgs.writeShellApplication {
        name = "glacier-restore";
        runtimeInputs = with pkgs; [
          openssh
          rsync
          sqlite
        ];
        text = ''
          [[ $# == 2 && $1 == mewsen@?* && -n $2 ]] ||
            { echo "Usage: nix run .#glacier-restore -- mewsen@ADDRESS BACKUP" >&2; exit 1; }
          cd -- "$2/var/lib"
          paths=(git/shared rancher/k3s/storage rancher/k3s/server/token pangolin-backup/db.sqlite k3s-backup/state.db)
          for path in "''${paths[@]}"; do
            [[ ! -L $path ]] || { echo "Unexpected symlink at $path" >&2; exit 1; }
          done
          [[ -d git/shared && -d rancher/k3s/storage && -s rancher/k3s/server/token ]] ||
            { echo "Incomplete Glacier backup" >&2; exit 1; }
          for db in pangolin-backup/db.sqlite k3s-backup/state.db; do
            [[ -s $db && $(sqlite3 -readonly "$db" 'PRAGMA integrity_check') == ok ]] ||
              { echo "Missing or damaged $db" >&2; exit 1; }
          done

          read -rp "Replace application data on $1? Type the SSH target to confirm: " reply
          [[ $reply == "$1" ]] || exit 1
          tmp=$(ssh -o StrictHostKeyChecking=yes "$1" 'test "$(hostname)" = glacier && mktemp -d /var/tmp/glacier.XXXXXXXXXX')
          [[ $tmp =~ ^/var/tmp/glacier\.[a-zA-Z0-9]{10}$ ]] || exit 1
          trap 'ssh "$1" "rm -rf -- $tmp"' EXIT
          rsync -aHR "''${paths[@]}" "$1:$tmp/"

          ssh -T "$1" "cat > $tmp/restore" <<'EOF'
            k3s=/var/lib/rancher/k3s
            for dir in /var/lib/git/shared $k3s/storage; do
              [[ -d $dir && -z $(ls -A "$dir") ]] || { echo "Expected empty $dir" >&2; exit 1; }
            done

            systemctl stop restic-backups-snowfall.timer
            systemctl stop restic-backups-snowfall.service pangolin-backup k3s-backup
            systemctl stop newt pangolin k3s
            k3s-killall.sh

            old=$(mktemp -d /var/lib/glacier-before-restore.XXXXXXXXXX)
            echo "Previous state saved in $old"
            mv /var/lib/pangolin/config/db/db.sqlite* $k3s/server $k3s/agent $old/
            install -d -m 700 $k3s/server $k3s/server/db
            rsync -aH --chown=git:git git/shared/ /var/lib/git/shared/
            install -m 600 -o pangolin -g fossorial pangolin-backup/db.sqlite /var/lib/pangolin/config/db/db.sqlite
            install -m 600 k3s-backup/state.db $k3s/server/db/state.db
            install -m 600 rancher/k3s/server/token $k3s/server/token
            rsync -aH --chown=root:root rancher/k3s/storage/ $k3s/storage/

            systemctl start k3s pangolin newt
            systemctl start restic-backups-snowfall.timer
          EOF
          ssh -t "$1" "cd $tmp && sudo bash -e restore"
        '';
      };
      glacier-enroll = pkgs.writeShellApplication {
        name = "glacier-enroll";
        runtimeInputs = with pkgs; [
          gnused
          mkpasswd
          openssh
          openssl
          sops
          ssh-to-age
        ];
        text = ''
          [[ $# == 2 && $1 != -* && $2 =~ ^age1[a-z0-9]+$ && -f flake.nix ]] ||
            { echo "Usage: nix run .#glacier-enroll -- root@ADDRESS PUBLIC_AGE_RECIPIENT" >&2; exit 1; }
          [[ ! -e secrets.yaml && ! -e .sops.yaml ]] ||
            { echo "Already enrolled. Use sops edit or sops updatekeys." >&2; exit 1; }
          host=$(ssh -n -o StrictHostKeyChecking=yes "$1" cat /etc/ssh/ssh_host_ed25519_key.pub | ssh-to-age)
          [[ $host =~ ^age1[a-z0-9]+$ && $host != "$2" ]] || exit 1

          read -rsp "Glacier login password for mewsen: " password
          echo >&2
          read -rsp "Confirm password: " confirm
          echo >&2
          [[ -n $password && $password == "$confirm" ]] || { echo "Empty or mismatched password" >&2; exit 1; }

          umask 077
          tmp=$(mktemp -d)
          trap 'rm -rf -- "$tmp"' EXIT

          ssh-keygen -q -t ed25519 -N "" -C glacier-backup -f "$tmp/storagebox"

          password_hash=$(mkpasswd -m yescrypt -s <<<"$password")
          unset password confirm
          restic_password=$(openssl rand -hex 32)
          server_secret=$(openssl rand -hex 32)
          storagebox_key=$(sed 's/^/  /' "$tmp/storagebox")

          sops encrypt --age "$2,$host" --filename-override secrets.yaml > "$tmp/encrypted" <<EOF
          password_hash: "$password_hash"
          restic_password: "$restic_password"
          server_secret: "$server_secret"
          storagebox_key: |
          $storagebox_key
          newt_id: ""
          newt_secret: ""
          EOF

          set -C
          printf 'creation_rules:\n  - path_regex: ^secrets[.]yaml$\n    age: "%s,%s"\n' "$2" "$host" > .sops.yaml
          cat "$tmp/encrypted" > secrets.yaml
          echo "Authorize this public key on the Storage Box:"
          cat "$tmp/storagebox.pub"
          echo "Verify with sops decrypt secrets.yaml >/dev/null before adding both YAML files to Git."
        '';
      };
      glacier-deploy = pkgs.writeShellApplication {
        name = "glacier-deploy";
        runtimeInputs = with pkgs; [
          git
          nixos-rebuild
          openssh
          ssh-to-age
        ];
        text = ''
          [[ ''${1:?Missing SSH target} != -* ]] || exit 1
          host=$(ssh -n -o StrictHostKeyChecking=yes "$1" cat /etc/ssh/ssh_host_ed25519_key.pub | ssh-to-age)
          if ! git ls-files --error-unmatch secrets.yaml >/dev/null || ! grep -Fq "recipient: $host" secrets.yaml; then
            echo "Enroll this host and git add secrets.yaml before deploying." >&2
            exit 1
          fi
          nixos-rebuild switch --flake .#glacier --target-host "$1" --build-host "$1" --ask-sudo-password
        '';
      };
      glacier-install = pkgs.writeShellApplication {
        name = "glacier-install";
        runtimeInputs = with pkgs; [
          git
          nixos-anywhere
          openssh
          ssh-to-age
        ];
        text = ''
          read -rp "Erase ''${1:?Missing server address}? Type the address to confirm: " reply
          [[ $reply == "$1" ]] || exit 1
          host=$(ssh -n -o StrictHostKeyChecking=yes "root@$1" cat /etc/ssh/ssh_host_ed25519_key.pub | ssh-to-age)
          if ! git ls-files --error-unmatch secrets.yaml >/dev/null || ! grep -Fq "recipient: $host" secrets.yaml; then
            echo "Enroll the rescue host and git add secrets.yaml before installing." >&2
            exit 1
          fi
          nixos-anywhere --flake .#glacier --copy-host-keys "root@$1"
          echo "Reboot requested. Close port 22 in Hetzner and point the DNS records to $1."
        '';
      };
    };
  };
}
