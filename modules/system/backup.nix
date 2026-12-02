{ inputs, ... }:
{
  flake.modules.nixos.backup = { config, lib, ... }:
    let
      secretsFile = ../../. + "/secrets/${config.networking.hostName}.yaml";
    in
    {
      imports = [ inputs.sops-nix.nixosModules.sops ];

      config = lib.mkIf (builtins.pathExists secretsFile) {
        sops.defaultSopsFile = secretsFile;
        sops.age.keyFile = "/var/lib/sops-nix/key.txt";
        sops.secrets = {
          restic_repository = { };
          restic_password = { };
          restic_ssh_key = { };
        };

        services.restic.backups.homelab = {
          repositoryFile = config.sops.secrets.restic_repository.path;
          passwordFile = config.sops.secrets.restic_password.path;
          extraOptions = [
            "'sftp.args=-i ${config.sops.secrets.restic_ssh_key.path} -o IdentitiesOnly=yes -o BatchMode=yes -o StrictHostKeyChecking=yes'"
          ];

          initialize = true;
          paths = [ "/home/aman" ] ++ lib.optional (config.fileSystems ? "/data") "/data";
          exclude = [ "/home/aman/.cache" ];
          pruneOpts = [ "--keep-daily 7" "--keep-weekly 4" "--keep-monthly 6" ];
          timerConfig = {
            OnCalendar = "daily";
            Persistent = true;
            RandomizedDelaySec = "30m";
          };
        };

        systemd.services.restic-backups-homelab = {
          after = lib.optional config.sops.useSystemdActivation "sops-install-secrets.service";
          requires = lib.optional config.sops.useSystemdActivation "sops-install-secrets.service";
          unitConfig.RequiresMountsFor = config.services.restic.backups.homelab.paths;
        };
      };
    };
}
