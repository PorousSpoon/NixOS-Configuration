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
  ];

  networking.hosts = {
    "192.168.1.3" = [
      "vaultwarden.home.microcloud.co.in"
      "immich.home.microcloud.co.in"
      "cloud.home.microcloud.co.in"
    ];
  };
}
