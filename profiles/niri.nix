{ pkgs, ... }:

pkgs.buildEnv {
  name = "niri";
  paths = with pkgs; [
    lan-mouse
    # niri
    mesa
    kickoff
    wpaperd
    stasis
    sunsetr
    hyprlock
    ironbar
    foot
    wiremix
    bluetui
    wl-clipboard
    grim
    slurp
  ];
}
