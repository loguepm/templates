{ pkgs, templates }:
pkgs.writeShellApplication {
  name = "init";
  runtimeInputs = [
    pkgs.ripgrep
    pkgs.gnused
    pkgs.jujutsu
  ];
  text = ''
    templates=${templates}
  ''
  + builtins.readFile ./init.sh;
}
