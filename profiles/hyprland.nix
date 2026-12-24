{ pkgs, ... }:

pkgs.buildEnv {
  name = "hyprland";
  paths = with pkgs; [
    lan-mouse
    # hyprland
    hyprpaper
    hypridle
    hyprsunset
    hyprshutdown
    hyprlock
    # hyprlauncher
    hyprpwcenter
    hyprcursor
    slurp
    grim
    wl-clipboard
    foot
    wiremix
    bluetui
    brightnessctl
    playerctl
  ];
} // {
  # host packages + services system-update checks/enables for (see README)
  requires = [
    { package = "greetd"; service = "greetd"; scope = "system"; }
    { package = "hyprland"; }
    { package = "pipewire"; service = "pipewire"; scope = "user"; }
    { package = "pipewire-pulse"; service = "pipewire-pulse"; scope = "user"; }
    { package = "pipewire-audio"; }
    { package = "wireplumber"; service = "wireplumber"; scope = "user"; }
    { package = "xdg-desktop-portal"; service = "xdg-desktop-portal"; scope = "user"; }
    { package = "xdg-desktop-portal-hyprland"; service = "xdg-desktop-portal-hyprland"; scope = "user"; }
    { package = "rtkit"; service = "rtkit-daemon"; scope = "system"; }
  ];
}
