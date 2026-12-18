{
  config,
  pkgs,
  ...
}:
{
  services.caddy = {
    enable = true;
    package = pkgs.caddy.withPlugins {
      plugins = [ "github.com/caddy-dns/desec@v1.1.0" ];
      hash = "sha256-Ha0Rmc9946Er9rT1qc0FxlglIjjYutDOras0LzKUf2M="; # Update hash when the package
    };

    environmentFile = config.sops.templates."caddy-env".path;

    virtualHosts."vaultwarden.home.microcloud.co.in".extraConfig = ''
      reverse_proxy 127.0.0.1:8222
      tls {
        dns desec {
          token {$DESEC_TOKEN}
        }
        propagation_delay 2m
        propagation_timeout 15m
      }
    '';
    virtualHosts."immich.home.microcloud.co.in".extraConfig = ''
      reverse_proxy 127.0.0.1:2283
      request_body { max_size 0 }
      tls {
        dns desec {
          token {$DESEC_TOKEN}
        }
        propagation_delay 2m
        propagation_timeout 15m
      }
    '';
    virtualHosts."cloud.home.microcloud.co.in".extraConfig = ''
      reverse_proxy 127.0.0.1:8080
      request_body { max_size 0 }
      tls {
        dns desec {
          token {$DESEC_TOKEN}
        }
        propagation_delay 2m
        propagation_timeout 15m
      }
    '';

    virtualHosts."beszel.home.microcloud.co.in".extraConfig = ''
      reverse_proxy 127.0.0.1:8090
      tls {
        dns desec {
          token {$DESEC_TOKEN}
        }
        propagation_delay 2m
        propagation_timeout 15m
      }
    '';

    virtualHosts."agh.home.microcloud.co.in".extraConfig = ''
      reverse_proxy 127.0.0.1:3000
      tls {
        dns desec {
          token {$DESEC_TOKEN}
        }
        propagation_delay 2m
        propagation_timeout 15m
      }
    '';
    virtualHosts."ntfy.home.microcloud.co.in".extraConfig = ''
      reverse_proxy 127.0.0.1:2586
      tls {
        dns desec {
          token {$DESEC_TOKEN}
        }
        propagation_delay 2m
        propagation_timeout 15m
      }
    '';
  };

  # Necessary for Nextcloud
  services.nginx.virtualHosts."cloud.home.microcloud.co.in".listen = [
    {
      addr = "127.0.0.1";
      port = 8080;
    }
  ];

  networking.firewall.allowedTCPPorts = [
    80
    443
    53
  ];
  networking.firewall.allowedUDPPorts = [
    53
    51820
  ];

  # sops
  sops = {
    secrets."desec_token" = { };
    templates."caddy-env" = {
      content = ''
        DESEC_TOKEN=${config.sops.placeholder."desec_token"}
      '';
      restartUnits = [ "caddy.service" ];
    };
  };
}
