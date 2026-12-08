# my_project

An OCaml project built with dune, developed and built with Nix (opam-nix):
the development shell, production and CI share the same dependencies.

## Usage

```sh
nix run ~/Development/templates#init -- -t ocaml -n my_tool
echo "use flake" > .envrc && direnv allow
dune test
```

`lib/` holds the logic (an `.mli` per module), `bin/` the entry point and
`test/` the Alcotest tests.

- `nix fmt` formats the tree, `jj fix` each changed commit (`treefmt.nix`).
- `nix flake check` builds, tests and checks formatting; `jj check` runs it on
  each commit not yet on `main`.

## Boundaries

- OCaml is pinned to 5.4.1: 5.5 waits for js_of_ocaml.
- ocaml-lsp-server is pinned to 1.25.0: 1.26.1 does not build with dune >= 3.25.
