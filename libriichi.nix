{
  rustPlatform,
  python3,

  pname ? "libriichi",
  version ? "0.1.0",
  src,
}:
rustPlatform.buildRustPackage {
  inherit pname version src;
  cargoLock.lockFile = ./Cargo.lock;
  cargoBuildFlags = [
    "-p"
    "libriichi"
    "--lib"
  ];
  nativeBuildInputs = [ python3 ];
  PYO3_PYTHON = "${python3}/bin/python3";
  doCheck = false;
}
