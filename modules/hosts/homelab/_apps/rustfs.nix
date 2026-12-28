{ config, ... }:
let
  port = 9000;
  consolePort = 9011; # 9001 is Prometheus
  s3Domain = "s3.internal.internetfeno.men";
  consoleDomain = "rustfs.internal.internetfeno.men";
in
{
  sops.secrets = {
    "rustfs/access_key" = { };
    "rustfs/secret_key" = { };
  };
  sops.templates."rustfs.env".content = ''
    RUSTFS_ACCESS_KEY=${config.sops.placeholder."rustfs/access_key"}
    RUSTFS_SECRET_KEY=${config.sops.placeholder."rustfs/secret_key"}
  '';

  services.rustfs = {
    enable = true;
    environmentFile = config.sops.templates."rustfs.env".path;
    settings = {
      RUSTFS_VOLUMES = "/mnt/DISKETTEN_drive/rustfs";
      RUSTFS_ADDRESS = "127.0.0.1:${toString port}";
      RUSTFS_CONSOLE_ADDRESS = "127.0.0.1:${toString consolePort}";
      RUSTFS_CONSOLE_ENABLE = "true";
      RUSTFS_OBS_LOGGER_LEVEL = "error";
      RUSTFS_CHECK_UPDATE = "false";
    };
  };

  # The data volume is on the Synology NFS share; do not start without it.
  systemd.services.rustfs.unitConfig.RequiresMountsFor = [ "/mnt/DISKETTEN_drive/rustfs" ];

  # S3 API: https://s3.internal.internetfeno.men (path-style addressing)
  services.nginx.virtualHosts."${s3Domain}" = {
    forceSSL = true;
    useACMEHost = "internal.internetfeno.men";
    extraConfig = ''
      ignore_invalid_headers off;
      client_max_body_size 0;
      proxy_buffering off;
      proxy_request_buffering off;
    '';
    locations."/" = {
      proxyPass = "http://127.0.0.1:${toString port}";
      extraConfig = ''
        proxy_http_version 1.1;
        proxy_set_header Connection "";
        proxy_cache_convert_head off;
        proxy_connect_timeout 5s;
        proxy_read_timeout 300s;
        proxy_send_timeout 300s;
        chunked_transfer_encoding off;
      '';
    };
  };

  # Console: https://rustfs.internal.internetfeno.men/rustfs/console/
  services.nginx.virtualHosts."${consoleDomain}" = {
    forceSSL = true;
    useACMEHost = "internal.internetfeno.men";
    extraConfig = ''
      client_max_body_size 0;
      proxy_buffering off;
      proxy_request_buffering off;
    '';
    locations."/" = {
      proxyPass = "http://127.0.0.1:${toString consolePort}";
      proxyWebsockets = true;
      extraConfig = ''
        proxy_connect_timeout 5s;
        proxy_read_timeout 300s;
        proxy_send_timeout 300s;
      '';
    };
  };
}
