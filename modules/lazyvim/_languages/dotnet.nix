{ pkgs, ... }:
{
  programs.lazyvim = {
    extras = {
      lang.dotnet.enable = true;
    };

    extraPackages = with pkgs; [
      csharpier
      fantomas
      _unstable.fsautocomplete
      _unstable.netcoredbg
      _unstable.omnisharp-roslyn
      (dotnetCorePackages.combinePackages [
        dotnetCorePackages.sdk_9_0-bin
        dotnetCorePackages.sdk_10_0-bin
        dotnetCorePackages.sdk_11_0-bin
      ])
    ];
  };
}
