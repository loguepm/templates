# my_project

A Nix project built with flake-parts, formatted and linted with treefmt.

## Usage

```sh
nix run ~/Development/templates#init -- -t nix -n my_tool
echo "use flake" > .envrc && direnv allow
```

- `nix fmt` formats the tree, `jj fix` each changed commit (`treefmt.nix`).
- `nix flake check` checks formatting and lints; `jj check` runs it on each
  commit not yet on `main`.
- CI runs `nix flake check` on Linux, and Dependabot updates the flake inputs
  and actions ([.github/workflows/README.md](.github/workflows/README.md)).
