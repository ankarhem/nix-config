{
  self,
  lib,
  inputs,
  ...
}:
let
  username = "idealpink";
  sopsKeyModule =
    { pkgs, ... }:
    {
      sops.age.keyFile =
        if pkgs.stdenv.hostPlatform.isLinux then
          "/home/${username}/.config/sops/age/age.key"
        else
          "/Users/${username}/.config/sops/age/age.key";
    };
in
{
  flake.modules = lib.mkMerge [
    (self.factory.user {
      inherit username;
      isAdmin = true;
    })
    {
      nixos.${username} = {
        imports = [
          sopsKeyModule
        ];
        users.users.${username} = {
          extraGroups = [ "podman" ];
          linger = true;
          openssh.authorizedKeys.keys = self.lib.authorizedKeys;
        };
      };

      darwin.${username} = {
        imports = [
          sopsKeyModule
        ];
      };
      homeManager.${username} = {
        home.sessionVariables = {
          SOPS_AGE_KEY_FILE = "$HOME/.config/sops/age/age.key";
        };
        imports =
          (with inputs.self.modules.homeManager; [
            git
            npm
            ssh
          ])
          ++ [
            sopsKeyModule
          ];
      };
    }
  ];
}
