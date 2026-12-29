{ pkgs, ... }:

pkgs.buildEnv {
  name = "niri";
  paths = with pkgs; [
    lan-mouse
    (import ./ironbar.nix { inherit pkgs; })
    mesa
    kickoff
    wpaperd
    stasis
    sunsetr
    hyprlock
    foot
    wiremix
    bluetui
    brightnessctl
    playerctl
    wl-clipboard
    grim
    slurp
    niri-session-manager
  ];
} // {
  # host packages + services system-update checks/enables for (see README)
  # shared configs/<name> that system-update stows along with this profile
  includes = [ "ironbar" ];
  requires = [
    { package = "greetd"; service = "greetd"; scope = "system"; }
    { package = "pipewire"; service = "pipewire"; scope = "user"; }
    { package = "pipewire-pulse"; service = "pipewire-pulse"; scope = "user"; }
    { package = "pipewire-audio"; }
    { package = "wireplumber"; service = "wireplumber"; scope = "user"; }
    { package = "xdg-desktop-portal"; service = "xdg-desktop-portal"; scope = "user"; }
    { package = "xdg-desktop-portal-wlr"; service = "xdg-desktop-portal-wlr"; scope = "user"; }
    { package = "rtkit"; service = "rtkit-daemon"; scope = "system"; }
  ];
}
