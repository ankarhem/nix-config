{
  self,
  inputs,
  ...
}:
{
  flake.modules.nixos.homelab =
    {
      lib,
      modulesPath,
      ...
    }:
    {
      imports = [
        "${modulesPath}/virtualisation/proxmox-lxc.nix"
        ./_tailscale.nix
        ./_fail2ban.nix
        ./_web-dev.nix
        ./_apps/default.nix
        "${self}/nixosModules/networking.nix"
      ]
      ++ (with inputs.self.modules.nixos; [
        ai
        attic
        attic-client
        auto-upgrade
        apotekskarta
        backups
        blog
        cli
        colemak
        ddns
        deploy
        fish
        fonts
        general
        gh
        gpg
        home-manager
        hon-stats
        idealpink
        lazyvim
        n8n
        nix
        norcevpn
        pds
        profilarr
        redlib
        secrets
        sshd
        tangled-knot
        threadfin
      ])
      ++ (with inputs.self.modules.generic; [
        constants
      ]);

      boot.isContainer = true;
      proxmoxLXC.manageNetwork = true;

      networking.networkmanager.enable = lib.mkForce false;
      # Custom Networking
      networking.custom.homelabIp = "192.168.1.126";
      networking.custom.synologyIp = "192.168.1.234";
      networking.custom.lanNetwork = "192.168.1.0/24";

      system.stateVersion = "24.05";

      home-manager.sharedModules = [
        inputs.self.modules.generic.constants
        inputs.self.modules.homeManager.homelab
      ];
    };

  flake.modules.homeManager.homelab =
    { pkgs, ... }:
    {
      home.stateVersion = "24.05";
      home.packages = with pkgs; [
        ffmpeg # agent-browser record, browser video, media conversion
        xvfb-run # headed browser / Electron runs without a display
      ];
    };
}
