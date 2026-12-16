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
        bind_hosts = [
          "192.168.1.3"
          "10.100.0.2"
        ];
        port = 53;
      };
    };
  };
  networking.firewall.allowedTCPPorts = [
    8384
    3000
  ];
}
