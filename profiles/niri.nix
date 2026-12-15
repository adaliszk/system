{ pkgs, ... }:

pkgs.buildEnv {
  name = "niri";
  paths = with pkgs; [
    lan-mouse
    # niri
    # fuzzel
    wpaperd
    stasis
    sunsetr
    hyprlock
    slurp
    grim
    ironbar
    foot
  ];
}
