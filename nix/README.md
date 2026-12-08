# my_project

A Nix project built with flake-parts, formatted with treefmt (nixfmt).

## Usage

```sh
nix run ~/Development/templates#init -- -t nix -n my_tool
echo "use flake" > .envrc && direnv allow
```

- `nix fmt` formats the tree, `jj fix` each changed commit (`treefmt.nix`).
- `nix flake check` checks formatting; `jj check` runs it on each commit not
  yet on `main`.
