{ inputs, ... }:
{
  flake.modules.nixos.norcevpn = {
    # Download profile from https://jetshop.openvpn.com/devices
    # Import and connect to profile
    # openvpn3 config-import --config ./norce.ovpn --name NorceVPN --persistent
    # openvpn3 session-start --config NorceVPN
    # openvpn3 session-manage --config NorceVPN --disconnect
    programs.openvpn3.enable = true;

    # Helper aliases
    environment.shellAliases = {
      norcevpn-up = "openvpn3 session-start --config NorceVPN";
      norcevpn-down = "openvpn3 session-manage --config NorceVPN --disconnect";
    };

    # https://github.com/NixOS/nixpkgs/pull/396940
    services.resolved.enable = true;

    # Keep forwarded traffic (exit-node clients, containers) out of the tunnel; mangle runs before Tailscale's filter/ts-forward ACCEPT
    networking.firewall.extraCommands = ''
      ip46tables -t mangle -D FORWARD -o tun+ -j DROP 2>/dev/null || true
      ip46tables -t mangle -A FORWARD -o tun+ -j DROP
    '';
    networking.firewall.extraStopCommands = ''
      ip46tables -t mangle -D FORWARD -o tun+ -j DROP 2>/dev/null || true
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
