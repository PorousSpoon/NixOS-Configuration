{ ... }: {
  imports = [
    # Services
    ./services/vaultwarden.nix
    ./services/immich.nix
    ./services/restic.nix
    ./services/nextcloud.nix

    # Network
    ./network/adguard-home.nix
    ./network/wireguard.nix

    # Server
    ./storage.nix
    ./caddy.nix

    # Monitoring tools
    ./monitoring/beszel.nix
    ./monitoring/ntfy.nix
  ];

  networking.hosts = {
    "192.168.1.3" = [
      "vaultwarden.home.microcloud.co.in"
      "immich.home.microcloud.co.in"
      "cloud.home.microcloud.co.in"
      "agh.home.microcloud.co.in"
      "beszel.home.microcloud.co.in"
      "ntfy.home.microcloud.co.in"
    ];
    "20.40.49.65" = [
      "ser01.home.microcloud.co.in"
    ];
  };
}
