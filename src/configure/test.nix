{ pkgs, configure }:
pkgs.runCommandLocal "configure-test"
  {
    nativeBuildInputs = [
      pkgs.jujutsu
      configure
    ];
  }
  ''
    # jj places per-repo config under XDG_CONFIG_HOME, not HOME, on macOS.
    export HOME=$TMPDIR/home XDG_CONFIG_HOME=$TMPDIR/config
    mkdir -p "$HOME" "$XDG_CONFIG_HOME"

    expect() {
      actual=$(jj config get "$1")
      if [ "$actual" != "$2" ]; then
        echo "$1: expected $2, got $actual" >&2
        exit 1
      fi
    }

    mkdir outside
    if (cd outside && configure); then
      echo "configure succeeded outside a jj repository" >&2
      exit 1
    fi
    if [ -e "$XDG_CONFIG_HOME/jj/repos" ]; then
      echo "configure wrote a config outside a jj repository" >&2
      exit 1
    fi

    jj git init repo
    cd repo
    configure
    configure
    expect fix.tools.treefmt.command '["env", "TMPDIR=.", "treefmt", "--quiet", "--no-cache", "--stdin", "$path"]'
    expect fix.tools.treefmt.patterns '["all()"]'
    expect aliases.check '["run", "--ignore-changes", "-r", "trunk()..@", "--", "nix", "flake", "check", "path:."]'
    expect aliases.push '["util", "exec", "--", "sh", "-c", "jj fix -s \"trunk()..@\" && jj check && jj git push \"$@\"", ""]'
    touch $out
  ''
