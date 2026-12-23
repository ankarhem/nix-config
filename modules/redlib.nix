{ inputs, ... }:
let
  port = 8087;
  anubisPort = 8089;
in
{
  flake.modules.nixos.redlib =
    { config, pkgs, ... }:
    {
      sops.secrets."redlib/reddit_cookie" = { };

      sops.templates."redlib.env".content = ''
        REDLIB_REDDIT_COOKIE=${config.sops.placeholder."redlib/reddit_cookie"}
      '';

      services.redlib = {
        enable = true;
        address = "127.0.0.1";
        package = pkgs.local.redlib;
        inherit port;

        settings = {
          REDLIB_SFW_ONLY = "on";
          REDLIB_ROBOTS_DISABLE_INDEXING = "on";
          # REDLIB_ENABLE_RSS = "on";
          REDLIB_BANNER = "Private instance";
        };
      };

      systemd.services.redlib.serviceConfig.EnvironmentFile = config.sops.templates."redlib.env".path;

      services.anubis.instances.redlib.settings = {
        TARGET = "http://127.0.0.1:${toString port}";
        BIND = "127.0.0.1:${toString anubisPort}";
        BIND_NETWORK = "tcp";
      };

      services.nginx.virtualHosts."redlib.internetfeno.men" = {
        forceSSL = true;
        useACMEHost = "internetfeno.men";
        locations."/" = {
          proxyPass = "http://127.0.0.1:${toString anubisPort}";
          extraConfig = ''
            proxy_http_version 1.1;
          '';
        };
      };
    };
}
