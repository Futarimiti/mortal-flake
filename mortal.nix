{
  stdenvNoCC,
  libriichi,
  python3,
  makeWrapper,

  pname ? "mortal",
  version,
  src,
}:
let
  pythonEnv = python3.withPackages (
    ps: with ps; [
      torch
      tqdm
      toml
      tensorboard
      numpy
    ]
  );
  suffix = if stdenvNoCC.hostPlatform.isDarwin then "dylib" else "so";
in
stdenvNoCC.mkDerivation {
  inherit pname version src;
  nativeBuildInputs = [ makeWrapper ];
  buildInputs = [
    pythonEnv
    libriichi
  ];
  installPhase = ''
    mkdir -p $out/mortal
    cp -r ${src}/mortal/* $out/mortal/

    # yes, we are renaming it to .so even on macOS
    cp ${libriichi}/lib/libriichi.${suffix} $out/mortal/libriichi.so

    makeWrapper ${pythonEnv}/bin/python3 $out/bin/mortal-python \
      --prefix PYTHONPATH : "$out/mortal" \
      --prefix LD_LIBRARY_PATH : "${libriichi}/lib"
  '';
}
