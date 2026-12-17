{
  inputs,
  lib,
  ...
}:
{
  flake.modules.nixos.chat =
    { pkgs, ... }:
    {
      home-manager.sharedModules = [
        inputs.self.modules.homeManager.chat
        {
          home.packages = with pkgs; [
            kdePackages.neochat
          ];
        }
      ];
    };
  flake.modules.darwin.chat =
    { pkgs, ... }:
    {
      home-manager.sharedModules = [
        inputs.self.modules.homeManager.chat
      ];
      homebrew.casks = [
        "legcord"
        "microsoft-teams"
      ];

      system.defaults.dock.persistent-apps = [
        "${pkgs.slack}/Applications/Slack.app/"
        "${pkgs._unstable.cinny-desktop}/Applications/Cinny.app/"
        "/Applications/Microsoft Teams.app/"
        "/Applications/legcord.app/"
        "/System/Applications/Messages.app/"
      ];
    };

  flake.modules.homeManager.chat =
    { pkgs, ... }:
    {
      home.packages =
        with pkgs;
        [
          slack
          _unstable.whisper-cpp
        ]
        ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
          legcord
          teams-for-linux
        ]
        ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
          _unstable.cinny-desktop
        ];
    };
}
