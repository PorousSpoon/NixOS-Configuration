{ config, ... }: {
  networking.wireguard.interfaces.wg0 = {
    ips = [ "10.100.0.2/32" ];
    privateKeyFile = config.sops.secrets."wg_nixos-gigabyte_key".path;
    peers = [
      # ser01
      {
        publicKey = "WCY6K/hrKfNH3AsmMMJfz7hNxUGYHurB7fDXcGANYVk=";
        endpoint = "ser01.home.microcloud.co.in:51820";
        allowedIPs = [ "10.100.0.0/24" ];
        persistentKeepalive = 25;
      }
    ];
  };

  networking.firewall.interfaces."wg0".allowedTCPPorts = [ 8090 ];

  # sops
  sops.secrets."wg_nixos-gigabyte_key" = {
    restartUnits = [ "wireguard-wg0.service" ];
  };
}
