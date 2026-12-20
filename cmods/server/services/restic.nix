{ config, pkgs, ... }:
let
  dumpDir = "/mnt/server/dumps";
  jobDump = name: "${dumpDir}/${name}";
in
{
  services.restic.backups = {
    vaultwarden = {
      repository = "/backup/restic-vaultwarden";
      passwordFile = config.sops.secrets."restic_password".path;
      initialize = true;
      paths = [
        "/mnt/server/vaultwarden"
        (jobDump "vaultwarden")
      ];
      exclude = [
        "/mnt/server/vaultwarden/db.sqlite3-wal"
        "/mnt/server/vaultwarden/db.sqlite3-shm"
      ];

      backupPrepareCommand = ''
        mkdir -p ${jobDump "vaultwarden"}
        ${pkgs.sqlite}/bin/sqlite3 /mnt/server/vaultwarden/db.sqlite3 ".backup '${jobDump "vaultwarden"}/vaultwarden-db.sqlite3'"
      '';

      pruneOpts = [
        "--keep-daily 7"
        "--keep-weekly 4"
      ];

      timerConfig = {
        OnCalendar = "daily";
        RandomizedDelaySec = "1h";
        Persistent = true;
      };
    };

    immich = {
      repository = "/backup/restic-immich";
      passwordFile = config.sops.secrets."restic_password".path;
      initialize = true;
      paths = [
        "/mnt/server/immich"
        (jobDump "immich")
      ];

      backupPrepareCommand = ''
        mkdir -p ${jobDump "immich"}
        ${pkgs.util-linux}/bin/runuser -u postgres -- \
          ${pkgs.postgresql}/bin/pg_dump --dbname=immich > ${jobDump "immich"}/immich.sql
      '';

      pruneOpts = [
        "--keep-daily 7"
        "--keep-weekly 4"
      ];
      timerConfig = {
        OnCalendar = "daily";
        RandomizedDelaySec = "1h";
        Persistent = true;
      };
    };

    nextcloud = {
      repository = "/backup/restic-nextcloud";
      passwordFile = config.sops.secrets."restic_password".path;
      initialize = true;
      paths = [
        "/mnt/server/nextcloud"
        "/var/lib/nextcloud"
        (jobDump "nextcloud")
      ];

      backupPrepareCommand = ''
        mkdir -p ${jobDump "nextcloud"}
        ${pkgs.util-linux}/bin/runuser -u postgres -- \
          ${pkgs.postgresql}/bin/pg_dump --dbname=nextcloud > ${jobDump "nextcloud"}/nextcloud.sql
      '';

      pruneOpts = [
        "--keep-daily 7"
        "--keep-weekly 4"
      ];
      timerConfig = {
        OnCalendar = "daily";
        RandomizedDelaySec = "1h";
        Persistent = true;
      };
    };

    beszel = {
      repository = "/backup/restic-beszel";
      passwordFile = config.sops.secrets."restic_password".path;
      initialize = true;
      paths = [
        "/mnt/server/beszel"
        (jobDump "beszel")
      ];
      exclude = [
        "/mnt/server/beszel/hub/beszel_data/*.db-wal"
        "/mnt/server/beszel/hub/beszel_data/*.db-shm"
      ];
      backupPrepareCommand = ''
        mkdir -p ${jobDump "beszel"}
        for db in /mnt/server/beszel/hub/beszel_data/*.db; do
          ${pkgs.sqlite}/bin/sqlite3 "$db" ".backup '${jobDump "beszel"}/beszel-$(basename "$db")'"
        done
      '';
      pruneOpts = [
        "--keep-daily 7"
        "--keep-weekly 4"
      ];
      timerConfig = {
        OnCalendar = "daily";
        RandomizedDelaySec = "1h";
        Persistent = true;
      };
    };

    ser01 = {
      repository = "sftp:restic@10.100.0.1:/mnt/data/restic";
      passwordFile = config.sops.secrets."restic_password_ser01".path;
      initialize = true;

      paths = [
        "/mnt/server/vaultwarden"
        "/mnt/server/immich"
        "/mnt/server/nextcloud"
        "/var/lib/nextcloud"
        "/mnt/server/beszel"
        (jobDump "ser01")
      ];

      exclude = [
        "/mnt/server/vaultwarden/db.sqlite3-wal"
        "/mnt/server/vaultwarden/db.sqlite3-shm"
        "/mnt/server/beszel/hub/beszel_data/*.db-wal"
        "/mnt/server/beszel/hub/beszel_data/*.db-shm"
      ];
      extraOptions = [
        "sftp.args='-i ${
          config.sops.secrets."restic_ssh_key".path
        } -o IdentitiesOnly=yes -o BatchMode=yes -o StrictHostKeyChecking=yes'"
      ];

      backupPrepareCommand = ''
        mkdir -p ${jobDump "ser01"}
        ${pkgs.sqlite}/bin/sqlite3 /mnt/server/vaultwarden/db.sqlite3 ".backup '${jobDump "ser01"}/vaultwarden-db.sqlite3'"
        ${pkgs.util-linux}/bin/runuser -u postgres -- ${pkgs.postgresql}/bin/pg_dump --dbname=immich > ${jobDump "ser01"}/immich.sql
        ${pkgs.util-linux}/bin/runuser -u postgres -- ${pkgs.postgresql}/bin/pg_dump --dbname=nextcloud > ${jobDump "ser01"}/nextcloud.sql
        for db in /mnt/server/beszel/hub/beszel_data/*.db; do
          [ -e "$db" ] || { echo "beszel db glob matched nothing"; exit 1; }
          ${pkgs.sqlite}/bin/sqlite3 "$db" ".backup '${jobDump "ser01"}/beszel-$(basename "$db")'"
        done
      '';

      pruneOpts = [
        "--keep-daily 7"
        "--keep-weekly 4"
      ];

      timerConfig = {
        OnCalendar = "daily";
        RandomizedDelaySec = "1h";
        Persistent = true;
      };
    };
  };

  # Below options are used so restic can reach ser01 to backup
  programs.ssh.knownHosts."ser01-wg" = {
    hostNames = [ "10.100.0.1" ];
    publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOLlUjMpIaGphI5rKprO8jEsPgjtnKC/JiKaUhbccIZt";
  };

  # sops
  sops.secrets = {
    "restic_password" = { };
    "restic_password_ser01" = { };
    "restic_ssh_key" = {
      mode = "0400";
    };
  };

  environment.systemPackages = [ pkgs.restic ];
}
