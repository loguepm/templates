{
  pkgs,
  templates,
  configure,
}:
pkgs.writeShellApplication {
  name = "init";
  runtimeInputs = [
    pkgs.ripgrep
    pkgs.gnused
    pkgs.jujutsu
    configure
  ];
  text = ''
    templates=${templates}
  ''
  + builtins.readFile ./init.sh;
}
