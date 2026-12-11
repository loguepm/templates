# shellcheck shell=bash
# The body of a writeShellApplication, after default.nix sets templates.
: "${templates:?}"

usage() {
  echo "usage: init -t|--template nix|ocaml -n|--name <name>" >&2
  echo "  name: lowercase letters, digits and _, starting with a letter" >&2
  exit 1
}

template=""
name=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    -t | --template)
      [ "$#" -ge 2 ] || usage
      template="$2"
      shift 2
      ;;
    -n | --name)
      [ "$#" -ge 2 ] || usage
      name="$2"
      shift 2
      ;;
    *) usage ;;
  esac
done

case "$template" in
  nix | ocaml) ;;
  *) usage ;;
esac
[[ "$name" =~ ^[a-z][a-z0-9_]*$ ]] || usage

if [ -e .jj ]; then
  echo "init: .jj/ already exists; this project is already initialised" >&2
  exit 1
fi

nix flake init --template "$templates#$template"

# rg exits with 1 when nothing matches: that is not an error here.
# --no-require-git: honour .gitignore before jj git init.
search() { rg --hidden --no-require-git "$@" . || [ "$?" -eq 1 ]; }

module="${name^}"
search --files-with-matches 'my_project|My_project' |
  while IFS= read -r file; do
    sed -i "s/my_project/${name}/g; s/My_project/${module}/g" "$file"
  done
search --files --glob '*my_project*' |
  while IFS= read -r file; do
    mv "$file" "${file//my_project/$name}"
  done

# Lock the inputs now, so that the first commit pins what it was built with.
nix flake lock
# Renaming changes line lengths: format with the project's own treefmt.
nix fmt

jj git init --colocate

# treefmt leaves the files it has no formatter for unchanged. It copies stdin
# to a file in $TMPDIR: at the project root, ocamlformat finds .ocamlformat (in
# /tmp it leaves the file unchanged without an error). jj fix runs one treefmt
# per file in parallel, and they time out sharing treefmt's cache database.
# shellcheck disable=SC2016 # $path is expanded by jj, not by the shell.
jj config set --repo fix.tools.treefmt.command '["env", "TMPDIR=.", "treefmt", "--quiet", "--no-cache", "--stdin", "$path"]'
jj config set --repo fix.tools.treefmt.patterns '["all()"]'

# path:. because jj run checks commits out under .jj/, which Git does not track.
jj config set --repo aliases.check '["run", "--ignore-changes", "-r", "trunk()..@", "--", "nix", "flake", "check", "path:."]'

jj commit -m "init: generate from the $template template"
