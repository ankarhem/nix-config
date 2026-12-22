{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  autoPatchelfHook,
  direnv,
  fd,
  ripgrep,
  claudeCode ? null,
}:

let
  version = "5.1.183";

  binaries = {
    x86_64-linux = {
      asset = "linux-x64";
      hash = "sha256-StYQGigOjZ5/5Cm66GeGj40BS91u092t0BmurYf0R80=";
    };
    aarch64-darwin = {
      asset = "darwin-arm64";
      hash = "sha256-o6nqHBgi/E/VDPoWUVAWnKPOBbOwrHf60N41I0g5Qec=";
    };
  };

  binary = binaries.${stdenv.hostPlatform.system};
in
stdenv.mkDerivation {
  pname = "omo-ai";
  inherit version;

  src = fetchurl {
    url = "https://github.com/code-yeongyu/oh-my-openagent/releases/download/v${version}/omo-${binary.asset}";
    inherit (binary) hash;
  };

  dontUnpack = true;
  dontStrip = true;

  nativeBuildInputs = [
    makeWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  installPhase = ''
    runHook preInstall

    install -Dm755 $src $out/bin/omo
    # The vendored pi-direnv extension shells out to `direnv export json`.
    wrapProgram $out/bin/omo \
      --prefix PATH : ${
        lib.makeBinPath [
          direnv
          fd
          ripgrep
        ]
      } \
      ${
        lib.optionalString (
          claudeCode != null
        ) "--set-default CLAUDE_CODE_EXECUTABLE ${lib.getExe claudeCode}"
      } \
      --set-default OMO_TELEMETRY 0 \
      --set-default OMO_SEND_ANONYMOUS_TELEMETRY 0

    runHook postInstall
  '';

  meta = {
    description = "Oh My OpenAgent standalone (Senpi edition) coding agent";
    homepage = "https://github.com/code-yeongyu/oh-my-openagent";
    mainProgram = "omo";
  };
}
