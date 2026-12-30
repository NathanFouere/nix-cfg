{
  config,
  ...
}:

{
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
              "nathan-fouere.com" = k3sBackend;
              "manon.nathan-fouere.com" = k3sBackend;
              "navidrome.nathan-fouere.com" = k3sBackend;
              "baikal.nathan-fouere.com" = k3sBackend;
              "jellyfin.nathan-fouere.com" = k3sBackend;
              "anki.nathan-fouere.com" = k3sBackend;
              "calibre.nathan-fouere.com" = k3sBackend;
              "chat.nathan-fouere.com" = k3sBackend;
              "ckikadit.nathan-fouere.com" = k3sBackend;
            };
        };
      };
    };
  };
}
