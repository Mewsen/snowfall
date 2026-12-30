{ den, inputs, ... }:
{
  den.hosts.x86_64-linux.glacier.users.mewsen = { };

  den.aspects.glacier = {
    includes = with den.aspects; [
      disk.disko
      services.backup
      services.glacier-commands
      services.git
      services.k3s
      services.pangolin
    ];

    nixos =
      {
        config,
        lib,
        modulesPath,
        pkgs,
        ...
      }:
      {
        imports = [
          (modulesPath + "/profiles/qemu-guest.nix")
          inputs.sops-nix.nixosModules.sops
        ];
        config = {
          sops = {
            defaultSopsFile =
              lib.throwIfNot (builtins.pathExists ../../../secrets.yaml)
                "Glacier requires secrets.yaml. Run glacier-enroll and git add secrets.yaml first."
                ../../../secrets.yaml;
            age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
            gnupg.sshKeyPaths = [ ];
            secrets = {
              password_hash.neededForUsers = true;
              restic_password = { };
              storagebox_key = { };
              server_secret = { };
              newt_id = { };
              newt_secret = { };
            };
            templates."pangolin.env" = {
              content = "SERVER_SECRET=${config.sops.placeholder.server_secret}\n";
              restartUnits = [ "pangolin.service" ];
            };
            templates."newt.env" = {
              content = ''
                NEWT_ID=${config.sops.placeholder.newt_id}
                NEWT_SECRET=${config.sops.placeholder.newt_secret}
              '';
              restartUnits = [ "newt.service" ];
            };
          };

          users = {
            mutableUsers = false;
            users.mewsen.hashedPasswordFile = config.sops.secrets.password_hash.path;
          };

          snowfall = {
            backup.enable = true;

            pangolin = {
              baseDomain = "axi.lat";
              address = "10.77.0.1";
              adminAddress = "10.77.0.2";
              connector.enable = true;
              privateResources.ssh = {
                alias = "glacier.axi.lat";
                port = 22;
              };
            };
          };

          system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;

          boot.initrd.kernelModules = [ "quota_v2" ];

          networking = {
            hostName = "glacier";
            useDHCP = true;
          };

          security.acme = {
            acceptTerms = true;
            defaults.email = "axi@tews.dev";
          };

          swapDevices = [
            {
              device = "/swapfile";
              size = 8192;
            }
          ];

          systemd = {
            slices = {
              system-backup.sliceConfig = {
                MemoryMax = "1G";
                MemorySwapMax = "1G";
                CPUQuota = "100%";
                TasksMax = 256;
              };
              system-pangolin.sliceConfig = {
                MemoryMax = "1G";
                MemorySwapMax = "1G";
                CPUQuota = "200%";
                TasksMax = 512;
              };
              "user-" = {
                overrideStrategy = "asDropin";
                sliceConfig = {
                  MemoryMax = "25%";
                  MemorySwapMax = "1G";
                  CPUQuota = "200%";
                  TasksMax = 1024;
                };
              };
            };
            services = {
              k3s.serviceConfig = {
                MemoryMax = "1536M";
                MemorySwapMax = "1G";
              };
              # glacier-deploy builds on the server. Pangolin needs about 6 GB, most of it in swap.
              nix-daemon.serviceConfig = {
                MemoryMax = "2G";
                MemorySwapMax = "6G";
              };
              quotaon = {
                wantedBy = [ "multi-user.target" ];
                restartIfChanged = false;
                serviceConfig = {
                  Type = "oneshot";
                  RemainAfterExit = true;
                  ExecStart = "${lib.getExe' pkgs.quota "quotaon"} -P /";
                };
              };
            };
          };

          disko.devices.disk.system = {
            type = "disk";
            device = "/dev/sda";
            content = {
              type = "gpt";
              partitions = {
                boot = {
                  size = "1M";
                  type = "EF02";
                };
                root = {
                  size = "100%";
                  content = {
                    type = "filesystem";
                    format = "ext4";
                    extraArgs = [
                      "-O"
                      "project,quota"
                    ];
                    mountpoint = "/";
                  };
                };
              };
            };
          };
        };
      };
  };
}
