{
  description = "Project templates";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    # The templates as flakes, to run their checks from the root.
    nix-template.url = "path:./nix";
    ocaml-template.url = "path:./ocaml";
  };

  outputs =
    inputs@{ self, ... }:
    let
      inherit (inputs) flake-parts;
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];

      flake.templates = {
        nix = {
          path = ./nix;
          description = "Nix project with flake-parts, treefmt and jj";
        };
        ocaml = {
          path = ./ocaml;
          description = "OCaml project built with Nix (opam-nix, dune)";
        };
      };

      perSystem =
        { pkgs, inputs', ... }:
        let
          treefmt = inputs'.ocaml-template.formatter;
        in
        {
          formatter = treefmt;

          apps.init = {
            type = "app";
            program = pkgs.lib.getExe (
              import ./init {
                inherit pkgs;
                templates = self;
              }
            );
            meta.description = "Create a project from a template and set up jj";
          };

          checks = {
            # Fails when a file is not formatted. Compared with git, as in
            # treefmt-nix: the dune formatter rewrites its files even when
            # unchanged.
            formatting =
              pkgs.runCommandLocal "check-formatting"
                {
                  nativeBuildInputs = [
                    pkgs.gitMinimal
                    treefmt
                  ];
                }
                ''
                  cp -r ${self} source
                  chmod -R u+w source
                  cd source
                  git init --quiet
                  git add .
                  treefmt --no-cache
                  git diff --exit-code
                  touch $out
                '';
            # Same as the templates' statix check, over the whole repository.
            statix = pkgs.runCommandLocal "statix-check" { } ''
              ${pkgs.lib.getExe pkgs.statix} check ${self}
              touch $out
            '';
            nix = inputs'.nix-template.checks.treefmt;
            ocaml = inputs'.ocaml-template.checks.tests;
          };

          devShells.default = inputs'.ocaml-template.devShells.default;
        };
    };
}
