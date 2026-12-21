{ pkgs, ... }:

pkgs.buildEnv {
  name = "photographer";
  paths = with pkgs; [
    darktable
  ];
}
