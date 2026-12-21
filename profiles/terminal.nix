{ pkgs, ... }:

pkgs.buildEnv {
  name = "terminal";
  paths = with pkgs; [
    tmux
    nushell
    starship
    zoxide
    ripgrep
    fd
    fzf
    yazi
    glow
    ffmpegthumbnailer
    poppler-utils
    p7zip
    unar
    xdg-utils
  ];
}
