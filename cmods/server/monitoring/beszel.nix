{ config, ... }: {
  services.beszel = {
    hub = {
      enable = true;
      dataDir = "/mnt/server/beszel/hub";
    };
    agent = {
      enable = true;
      dataDir = "/mnt/server/beszel/agent";
      environmentFile = config.sops.templates."beszel-agent-env".path;
      environment = {
        HUB_URL = "http://127.0.0.1:8090";
        KEY = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHW3JLbtd2hejJ2recnxfmVJKLmTBV7ibrquvkcSHQ+z";
      };
      smartmon = {
        enable = true;
        deviceAllow = [
          "/dev/sda"
          "/dev/sdb"
        ];
      };
    };
  };
  sops = {
    secrets."beszel_nixos-gigabyte_token" = { };
    templates."beszel-agent-env" = {
      content = ''
        TOKEN=${config.sops.placeholder."beszel_nixos-gigabyte_token"}
      '';
      restartUnits = [ "beszel-agent.service" ];
    };
  };
  users.groups.beszel-data = { };
  systemd.services.beszel-hub.serviceConfig = {
    SupplementaryGroups = [ "beszel-data" ];
  };
}
