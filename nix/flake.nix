{
  description = "my_project";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs:
    let
      inherit (inputs) flake-parts treefmt-nix;
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];

      # Sets `formatter` and `checks.treefmt`, which fails when a file is not
      # formatted.
      imports = [ treefmt-nix.flakeModule ];

      perSystem =
        { config, pkgs, ... }:
        {
          treefmt = import ./treefmt.nix;

          # treefmt only applies statix fixes; this also fails on the warnings
          # statix cannot fix.
          checks.statix = pkgs.runCommandLocal "statix-check" { } ''
            ${pkgs.lib.getExe config.treefmt.programs.statix.package} check ${./.}
            touch $out
          '';

          devShells.default = pkgs.mkShellNoCC {
            packages = [
              pkgs.nixd
              pkgs.nixfmt
              config.treefmt.build.wrapper
            ];
          };
        };
    };
}
