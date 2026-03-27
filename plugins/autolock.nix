{
  lib,
  stdenv,
  libiconv,
  craneLib,
  fetchFromGitHub,
}:
let
  version = "0.2.2";
in
craneLib.buildPackage {
  inherit version;

  pname = "zellij-autolock";

  src = fetchFromGitHub {
    owner = "fresh2dev";
    repo = "zellij-autolock";
    tag = version;
    hash = "sha256-uU7wWSdOhRLQN6cG4NvA9yASlvRwB6gggX89B5K9dyQ=";
  };

  strictDeps = true;

  cargoHash = "sha256-ULBQN+EBvyEIdoaLpiMNqoDEQ8Lu0Sc3OeweuKMiIU0=";

  cargoExtraArgs = "--target wasm32-wasip1";

  postPatch = ''
    substituteInPlace Cargo.toml --replace-fail \
      'version = "0.1.0"' \
      'version = "${version}"'
  '';

  # Tests currently need to be run via `cargo wasi` which
  # isn't packaged in nixpkgs yet...
  doCheck = false;

  buildInputs = [
    # Add additional build inputs here
  ]
  ++ lib.optionals stdenv.isDarwin [
    # Additional darwin specific inputs can be set here
    libiconv
  ];
}
