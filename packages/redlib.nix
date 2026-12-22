{
  lib,
  rustPlatform,
  fetchFromGitHub,
  perl,
  git,
  cmake,
}:

# Newer than nixpkgs' redlib and includes fixes for Reddit blocking anonymous
# requests (session-based backends, unmerged upstream fixes).
rustPlatform.buildRustPackage (_: {
  pname = "redlib";
  version = "2026.1210.1";

  src = fetchFromGitHub {
    owner = "Nachtalb";
    repo = "redlib";
    rev = "e3deb34d39408d7548c212423a2c71812824f759";
    hash = "sha256-k0Bl44D0m+sXaFYTrIHDtWgLnN8KnzngUPb37Ol8SC8=";
  };

  __structuredAttrs = true;

  cargoHash = "sha256-nDGwXOIb7JjnV9mvghUoh6qe/3OSiBKL+S1iUASNf90=";

  doCheck = false;
  dontCargoUseSystemLibs = true;
  # btls-sys builds vendored BoringSSL: patches via git, cmake build, bindgen
  nativeBuildInputs = [
    perl
    git
    cmake
    rustPlatform.bindgenHook
  ];
  dontUseCmakeConfigure = true;

  meta = {
    description = "Private front-end for Reddit";
    homepage = "https://github.com/Nachtalb/redlib";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ KP64 ];
    mainProgram = "redlib";
  };
})
