{ config, ... }: {
  services.ntfy-sh = {
    enable = true;
    settings = {
      enable-login = true;
      behind-proxy = true;
      base-url = "https://ntfy.home.microcloud.co.in";
      listen-http = "127.0.0.1:2586";
      auth-default-access = "deny-all";
    };
    environmentFile = config.sops.templates."ntfy-env".path;
  };
  sops = {
    secrets."ntfy_user_zulu_hash" = { };
    templates."ntfy-env" = {
      content = ''
        NTFY_AUTH_USERS='zulu:${config.sops.placeholder."ntfy_user_zulu_hash"}:admin'
      '';
    };
  };
  users.groups.ntfy-data = { };
  systemd.services.ntfy-sh.serviceConfig = {
    SupplementaryGroups = [ "ntfy-data" ];
  };
}
