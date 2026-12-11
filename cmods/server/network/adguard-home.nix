{
  lib,
  config,
  pkgs,
  ...
}:
{
  services.adguardhome = {
    enable = true;
    package = pkgs.adguardhome;
    mutableSettings = true;
    settings = {
      http.address = "0.0.0.0:3000";
      dns = {
        bind_hosts = [ "192.168.1.3" ];
        port = 53;
      };
    };
  };
}
