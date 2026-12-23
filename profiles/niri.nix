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
    foot
    wiremix
    bluetui
    wl-clipboard
    grim
    slurp
  ];
}
