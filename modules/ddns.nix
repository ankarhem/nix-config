{ ... }:
{
  flake.modules.nixos.ddns =
    { config, pkgs, ... }:
    {
      sops.templates."cloudflare-ddns.env".content = ''
        CLOUDFLARE_API_TOKEN=${config.sops.placeholder."cloudflare/dns_token"}
      '';

      # Every other name pointing home is a CNAME to one of these apexes.
      services.cloudflare-ddns = {
        enable = true;
        credentialsFile = config.sops.templates."cloudflare-ddns.env".path;
        domains = [
          "ankarhem.dev"
          "internetfeno.men"
        ];
        proxied = "true";
        provider.ipv6 = "none";
      };

      systemd.tmpfiles.settings.wan-ip = {
        "/var/lib/wan-ip".d = { };
        "/var/lib/wan-ip/ip".f = { };
        "/var/lib/wan-ip/nginx-allow.conf".f = { };
      };

      systemd.services.wan-ip = {
        description = "Publish the public IPv4 address for nginx and fail2ban";
        wants = [ "network-online.target" ];
        after = [ "network-online.target" ];
        wantedBy = [ "multi-user.target" ];
        startAt = "*:0/5";
        path = [ pkgs.curl ];
        serviceConfig.Type = "oneshot";
        script = ''
          cd /var/lib/wan-ip
          ip=$(curl -4fsS --max-time 10 https://cloudflare.com/cdn-cgi/trace | sed -n 's/^ip=//p')
          [[ $ip =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || { echo "unexpected IP: '$ip'" >&2; exit 1; }
          [ "$ip" != "$(cat ip)" ] || exit 0
          echo "allow $ip;" > nginx-allow.conf
          systemctl try-reload-or-restart nginx.service
          echo "$ip" > ip
          echo "WAN IP is now $ip"
        '';
      };
    };
}
