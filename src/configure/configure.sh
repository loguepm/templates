# shellcheck shell=bash
# The body of a writeShellApplication.

if ! jj root >/dev/null 2>&1; then
  echo "configure: not in a jj repository; run jj git init --colocate first" >&2
  exit 1
fi

# treefmt leaves the files it has no formatter for unchanged. It copies stdin
# to a file in $TMPDIR: at the project root, ocamlformat finds .ocamlformat (in
# /tmp it leaves the file unchanged without an error). jj fix runs one treefmt
# per file in parallel, and they time out sharing treefmt's cache database.
# shellcheck disable=SC2016 # $path is expanded by jj, not by the shell.
jj config set --repo fix.tools.treefmt.command '["env", "TMPDIR=.", "treefmt", "--quiet", "--no-cache", "--stdin", "$path"]'
jj config set --repo fix.tools.treefmt.patterns '["all()"]'

# path:. because jj run checks commits out under .jj/, which Git does not track.
jj config set --repo aliases.check '["run", "--ignore-changes", "-r", "trunk()..@", "--", "nix", "flake", "check", "path:."]'

# jj fix may rewrite the commits, so jj check runs after it, on what is pushed.
# The trailing "" is sh's $0: the alias arguments go to "$@".
jj config set --repo aliases.push '["util", "exec", "--", "sh", "-c", "jj fix -s \"trunk()..@\" && jj check && jj git push \"$@\"", ""]'
