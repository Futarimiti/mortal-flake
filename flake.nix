{
  description = "A fast and strong AI for riichi mahjong, powered by Rust and deep reinforcement learning";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs";
    flake-parts.url = "github:hercules-ci/flake-parts";
    mortal = {
      url = "github:Equim-chan/Mortal";
      flake = false;
    };
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      perSystem =
        { pkgs, ... }:
        {
          packages = rec {
            default = mortal;
            mortal = pkgs.callPackage ./mortal.nix {
              src = inputs.mortal;
              version = "0.1.0";
              inherit libriichi;
            };
            libriichi = pkgs.callPackage ./libriichi.nix {
              src = inputs.mortal;
              version = "0.1.0";
            };
            py-libriichi = pkgs.callPackage ./py-libriichi.nix {
              src = inputs.mortal;
              version = "0.1.0";
            };
          };
        };

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
    };

  nixConfig = {
    extra-substituters = [ "https://futarimiti.cachix.org" ];
    extra-trusted-public-keys = [
      "futarimiti.cachix.org-1:IGMsvnbRz4LniUy06SNfCVJfLxt6rV3c33//Fb75/2g=c"
    ];
  };
}
