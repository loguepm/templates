{ pkgs }:
pkgs.writeShellApplication {
  name = "configure";
  runtimeInputs = [ pkgs.jujutsu ];
  text = builtins.readFile ./configure.sh;
}
