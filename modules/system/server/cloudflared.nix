{
  config,
  lib,
  ...
}:

{
  options.custom.k3s.masterNodeAddr = lib.mkOption {
    type = lib.types.str;
    description = "IP address of the k3s master node";
  };

  config = {
    services.cloudflared = {
      enable = true;
      tunnels = {
        "ba6598c7-7b06-4fc2-a206-a90df5d418ac" = {
          credentialsFile = "/run/agenix/cloudflared-tunnel-cred";
          default = "http_status:404";
          ingress =
            let
              k3sBackend = "http://${config.custom.k3s.masterNodeAddr}:30000";
            in
            {
              "traefik.nathan-fouere.com" = k3sBackend;
              "flux.nathan-fouere.com" = k3sBackend;
              "api-strategia.nathan-fouere.com" = k3sBackend;
              "strategia.nathan-fouere.com" = k3sBackend;
              "api-president-challenge.nathan-fouere.com" = k3sBackend;
              "president-challenge.nathan-fouere.com" = k3sBackend;
              "rustfs-president-challenge.nathan-fouere.com" = k3sBackend;
              "rustfs-console-president-challenge.nathan-fouere.com" = k3sBackend;
              "siyuan.nathan-fouere.com" = k3sBackend;
              "baikal.nathan-fouere.com" = k3sBackend;
              "jellyfin.nathan-fouere.com" = k3sBackend;
              "radarr.nathan-fouere.com" = k3sBackend;
              "sonarr.nathan-fouere.com" = k3sBackend;
              "prowlarr.nathan-fouere.com" = k3sBackend;
              "qbittorrent.nathan-fouere.com" = k3sBackend;
              "nathan-fouere.com" = k3sBackend;
              "bazarr.nathan-fouere.com" = k3sBackend;
              "audiobookshelf.nathan-fouere.com" = k3sBackend;
              "lidarr.nathan-fouere.com" = k3sBackend;
              "navidrome.nathan-fouere.com" = k3sBackend;
              "grafana.nathan-fouere.com" = k3sBackend;
              "prometheus-monitoring.nathan-fouere.com" = k3sBackend;
              "prometheus-alerts.nathan-fouere.com" = k3sBackend;
              "cleanuparr.nathan-fouere.com" = k3sBackend;
              "manon.nathan-fouere.com" = k3sBackend;
              "hermes.nathan-fouere.com" = k3sBackend;
              "anki.nathan-fouere.com" = k3sBackend;
              "chat.nathan-fouere.com" = k3sBackend;
            };
        };
      };
    };
  };
}
