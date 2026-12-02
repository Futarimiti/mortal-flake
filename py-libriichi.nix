{
  rustPlatform,
  python3,

  pname ? "py-libriichi",
  version ? "0.1.0",
  src,

  moduleName ? "riichi",
}:
python3.pkgs.buildPythonPackage {
  inherit pname version src;
  format = "pyproject";

  buildAndTestSubdir = "libriichi";

  cargoDeps = rustPlatform.importCargoLock { lockFile = ./Cargo.lock; };

  # Maturin derives the Python module name from `[lib] name` in
  # `libriichi/Cargo.toml`, which upstream sets to `riichi`. PyO3, however,
  # generates the C init symbol (`PyInit_<name>`) from the *function* name
  # passed to `#[pymodule]`, and upstream currently names that function
  # `libriichi`. The result is a wheel that ships `riichi/riichi.so` expecting
  # `PyInit_riichi`, but a compiled library that only exports
  # `PyInit_libriichi`. Importing then fails with:
  #
  #   ImportError: dynamic module does not define module export function
  #   (PyInit_riichi)
  #
  # This patch renames the function to `riichi` to align with the exported
  # symbol with the module name Maturin produces. Alternatively, you can rename
  # `[lib] name` to `libriichi` (and change `pythonImportsCheck` back to
  # `libriichi`). Once either change lands upstream, drop this patch.
  postPatch = ''
    substituteInPlace libriichi/src/lib.rs --replace-fail \
      'fn libriichi(' 'fn ${moduleName}('
  '';

  nativeBuildInputs = with rustPlatform; [
    cargoSetupHook
    maturinBuildHook
  ];

  pythonImportsCheck = [ moduleName ];
}
