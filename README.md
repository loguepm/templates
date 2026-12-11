# Nix templates

Nix flake templates to start new projects with their development environment,
formatters and CI checks already in place.

## Usage

```sh
nix run ~/Development/templates#init -- -t <template> -n <name>
```

In a repository cloned from a project made with `init`, restore the jj
settings, which jj keeps outside the repository:

```sh
nix run ~/Development/templates#configure
```

- `nix`: flake-parts and treefmt ([nix/README.md](nix/README.md)).
- `ocaml`: dune and opam-nix ([ocaml/README.md](ocaml/README.md)).

`nix flake check` at the root also checks and tests each template.
