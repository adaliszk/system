{ pkgs, ... }:

pkgs.buildEnv {
  name = "ironbar";
  paths = with pkgs; [
    ironbar
  ];
}
