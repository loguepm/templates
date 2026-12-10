{
  description = "my_project";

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
    # Our own opam-repository, so that `nix flake update` also refreshes the
    # opam packages instead of relying on the one locked by opam-nix.
    opam-repository = {
      url = "github:ocaml/opam-repository";
      flake = false;
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs:
    let
      inherit (inputs) flake-parts opam-nix treefmt-nix;

      package = "my_project";

      # Development tools, resolved with the project so that they share its
      # compiler and dependencies. ocaml-lsp-server 1.26.1 does not build with
      # dune >= 3.25; ocamlformat follows .ocamlformat.
      devTools = {
        ocaml-lsp-server = "1.25.0";
        ocamlformat = "0.28.1";
        utop = "*";
      };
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
        {
          config,
          pkgs,
          system,
          ...
        }:
        let
          # The compiler is pinned on purpose: changing it is a decision of its
          # own. OCaml 5.5 waits for js_of_ocaml, which requires ocaml < 5.5.
          scope = opam-nix.lib.${system}.buildDuneProject { resolveArgs.with-test = true; } package ./. (
            { ocaml-base-compiler = "5.4.1"; } // devTools
          );
        in
        {
          treefmt = import ./treefmt.nix { inherit pkgs scope; };

          # treefmt only applies statix fixes; this also fails on the warnings
          # statix cannot fix.
          checks.statix = pkgs.runCommandLocal "statix-check" { } ''
            ${pkgs.lib.getExe config.treefmt.programs.statix.package} check ${./.}
            touch $out
          '';

          packages.default = scope.${package};

          # Building the package runs the tests (opam-nix: dune @runtest).
          checks.tests = config.packages.default;

          devShells.default = pkgs.mkShell {
            inputsFrom = [ scope.${package} ];
            packages = [
              scope.ocaml-lsp-server
              scope.ocamlformat
              scope.utop
              pkgs.nixd
              pkgs.nixfmt
              config.treefmt.build.wrapper
            ];
          };
        };
    };
}
