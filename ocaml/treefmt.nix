{ pkgs, scope }:
{
  projectRootFile = "flake.nix";

  programs = {
    nixfmt.enable = true;
    deadnix.enable = true;
    statix.enable = true;
    actionlint.enable = true;
    zizmor.enable = true;
    shellcheck.enable = true;
    yamlfmt = {
      enable = true;
      # yamlfmt drops blank lines by default.
      settings.formatter.retain_line_breaks_single = true;
    };
    mdformat.enable = true;
    ocamlformat = {
      enable = true;
      # opam-nix packages do not set meta.mainProgram, which treefmt-nix needs.
      package = pkgs.lib.addMetaAttrs { mainProgram = "ocamlformat"; } scope.ocamlformat;
    };
  };

  # `dune format-dune-file` prints to stdout; treefmt needs in-place edits.
  settings.formatter.dune = {
    command = pkgs.writeShellScriptBin "dune-format-in-place" ''
      for file in "$@"; do
        if ${scope.dune}/bin/dune format-dune-file "$file" > "$file.tmp"; then
          mv "$file.tmp" "$file"
        else
          rm -f "$file.tmp"
          exit 1
        fi
      done
    '';
    includes = [
      "dune"
      "*/dune"
      "dune-project"
      "dune-workspace"
    ];
  };
}
