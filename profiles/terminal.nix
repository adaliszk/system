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
    unrar-free
    xdg-utils
    mediainfo
    ffmpeg
    imagemagick
    # under share/ so its loose LICENSE/README don't collide with other profiles
    (linkFarm "yazi-plugins" {
      "share/yazi/plugins/split-tabs.yazi" = yaziPlugins.split-tabs;
      "share/yazi/plugins/mediainfo.yazi" = yaziPlugins.mediainfo;
    })
  ];
}
