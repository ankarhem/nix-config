{ inputs, ... }:
{
  flake.modules.nixos.norcevpn =
    { pkgs, ... }:
    {
      # Download profile from https://jetshop.openvpn.com/devices
      # Import and connect to profile
      # openvpn3 config-import --config ./norce.ovpn --name NorceVPN --persistent
      # openvpn3 session-start --config NorceVPN
      # openvpn3 session-manage --config NorceVPN --disconnect
      programs.openvpn3 = {
        enable = true;
        # Prevent GLib from launching a GUI browser over SSH or without a display,
        # so openvpn3 falls back to printing the web-auth URL in the terminal.
        package = pkgs.symlinkJoin {
          name = "openvpn3";
          paths = [ pkgs.openvpn3 ];
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            wrapProgram $out/bin/openvpn3 \
              --run 'if [ -n "''${SSH_CONNECTION:-}" ] || { [ -z "''${DISPLAY:-}" ] && [ -z "''${WAYLAND_DISPLAY:-}" ]; }; then export GIO_LAUNCH_DESKTOP=/nonexistent GIO_USE_PORTALS=0; fi'
          '';
        };
      };

      # Helper aliases
      environment.shellAliases = {
        norcevpn-up = "openvpn3 session-start --config NorceVPN";
        norcevpn-down = "openvpn3 session-manage --config NorceVPN --disconnect";
      };

      # https://github.com/NixOS/nixpkgs/pull/396940
      services.resolved.enable = true;
      # openvpn3-service-netcfg runs as the unprivileged `openvpn` user and needs polkitd
      # (with its shipped net.openvpn.v3.rules) to register the VPN's DNS in systemd-resolved.
      security.polkit.enable = true;

      # Keep forwarded traffic (exit-node clients, containers) out of the tunnel; mangle runs before Tailscale's filter/ts-forward ACCEPT
      networking.firewall.extraCommands = ''
        ip46tables -t mangle -D FORWARD -o tun+ -j DROP 2>/dev/null || true
        ip46tables -t mangle -A FORWARD -o tun+ -j DROP
        # Only connections this host initiates may use the tunnel: drop new inbound
        # connections on it (other VPN clients sit inside ranges the internal vhosts allow)
        ip46tables -D nixos-fw -i tun+ -m conntrack --ctstate NEW -j DROP 2>/dev/null || true
        ip46tables -I nixos-fw 1 -i tun+ -m conntrack --ctstate NEW -j DROP
      '';
      networking.firewall.extraStopCommands = ''
        ip46tables -t mangle -D FORWARD -o tun+ -j DROP 2>/dev/null || true
        ip46tables -D nixos-fw -i tun+ -m conntrack --ctstate NEW -j DROP 2>/dev/null || true
      '';
    };

  flake.modules.darwin.norcevpn = {
    homebrew.casks = [
      "openvpn-connect"
    ];
    system.defaults.dock.persistent-apps = [
      "/Applications/OpenVPN Connect/OpenVPN Connect.app/"
    ];
  };
}
