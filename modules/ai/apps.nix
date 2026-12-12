{ inputs, ... }:
{
  flake.modules.homeManager.ai-apps =
    { lib, pkgs, ... }:
    let
      llm-agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      home.packages = [
        llm-agents.herdr
        llm-agents.herdr-core
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
        llm-agents.herdr-app
        llm-agents.antigravity-cli
      ];
    };
}
