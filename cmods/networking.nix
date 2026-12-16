{ ... }: {
  networking = {
    hostName = "nixos-gigabyte";
    useDHCP = false;

    networkmanager = {
      enable = true;
      unmanaged = [ "enp2s0" ];
    };

    interfaces.enp2s0 = {
      useDHCP = false;
      ipv4.addresses = [
        {
          address = "192.168.1.3";
          prefixLength = 24;
        }
      ];
    };

    defaultGateway = "192.168.1.1";
    nameservers = [ "192.168.1.1" ];

    # The below ports need to be open for KDE Connect
    firewall = rec {
      trustedInterfaces = [ "wg0" ];
      allowedTCPPorts = [ 8384 ];
      allowedUDPPorts = allowedTCPPorts;
    };
  };
}
