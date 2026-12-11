{
  description = "Project templates";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    opam-nix = {
      url = "github:tweag/opam-nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        opam-repository.follows = "opam-repository";
      };
    };
    opam-repository = {
      url = "github:ocaml/opam-repository";
      flake = false;
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # The templates as flakes, to run their checks from the root. Their inputs
    # follow the root's: Dependabot only updates direct inputs.
    nix-template = {
      url = "path:./nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
        treefmt-nix.follows = "treefmt-nix";
      };
    };
    ocaml-template = {
      url = "path:./ocaml";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
        opam-nix.follows = "opam-nix";
        opam-repository.follows = "opam-repository";
        treefmt-nix.follows = "treefmt-nix";
      };
    };
  };

  outputs =
    inputs@{ self, ... }:
    let
      inherit (inputs) flake-parts;
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "aarch64-darwin"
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
          configure = import ./src/configure { inherit pkgs; };
        in
        {
          formatter = treefmt;

          apps.init = {
            type = "app";
            program = pkgs.lib.getExe (
              import ./src/init {
                inherit pkgs configure;
                templates = self;
              }
            );
            meta.description = "Create a project from a template and set up jj";
          };

          apps.configure = {
            type = "app";
            program = pkgs.lib.getExe configure;
            meta.description = "Set up jj fix and check in an existing repository";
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
            # The templates ship the root's CI: change it here, then copy it.
            templates-ci = pkgs.runCommandLocal "templates-ci" { } ''
              for template in nix ocaml; do
                for file in .github/workflows/ci.yml .github/workflows/README.md .github/dependabot.yml; do
                  diff -u ${self}/$file ${self}/$template/$file
                done
              done
              touch $out
            '';
            configure = import ./src/configure/test.nix { inherit pkgs configure; };
            nix = inputs'.nix-template.checks.treefmt;
            ocaml = inputs'.ocaml-template.checks.tests;
          };

          devShells.default = inputs'.ocaml-template.devShells.default;
        };
    };
}
