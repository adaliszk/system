{ pkgs, ... }:

pkgs.buildEnv {
  name = "niri";
  paths = with pkgs; [
    lan-mouse
    # niri
    kickoff
    wpaperd
    stasis
    sunsetr
    hyprlock
    ironbar
    foot
    wiremix
    bluetui
  ];
}
