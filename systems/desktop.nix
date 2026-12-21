{
  pkgs,
  systemManager,
  system,
  ...
}@args:

let
  fontEnv = pkgs.buildEnv {
    name = "system-fonts";
    paths = with pkgs; [
      nerd-fonts.fira-code
      nerd-fonts.fira-mono
      nerd-fonts.jetbrains-mono
      nerd-fonts.commit-mono
      nerd-fonts.arimo
      noto-fonts
      noto-fonts-color-emoji
      noto-fonts-cjk-sans
      inter
    ];
  };
  usbAutomount = pkgs.writeShellScript "usb-automount" ''
    set -euo pipefail
    dev="/dev/$1"
    mnt="/run/media/$1"
    mkdir -p "$mnt"
    uid=$(${pkgs.coreutils}/bin/id -u adaliszk)
    gid=$(${pkgs.coreutils}/bin/id -g adaliszk)
    ${pkgs.util-linux}/bin/mount "$dev" "$mnt" -o nosuid,nodev,uid=$uid,gid=$gid,umask=022 2>/dev/null \
      || ${pkgs.util-linux}/bin/mount "$dev" "$mnt" -o nosuid,nodev
  '';
  usbAutomountRemove = pkgs.writeShellScript "usb-automount-remove" ''
    set -euo pipefail
    mnt="/run/media/$1"
    ${pkgs.util-linux}/bin/umount "$mnt" 2>/dev/null || true
    rmdir "$mnt" 2>/dev/null || true
  '';
  config = {
    nixpkgs.hostPlatform = system;
    environment.systemPackages = with pkgs; [
      cloudflare-warp
    ];
    systemd.services.warp-svc = {
      description = "Cloudflare Zero Trust Client Daemon";
      after = [ "pre-network.target" ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "simple";
        ExecStart = "${pkgs.cloudflare-warp}/bin/warp-svc";
        CapabilityBoundingSet = "CAP_NET_ADMIN CAP_NET_BIND_SERVICE CAP_SYS_PTRACE CAP_DAC_OVERRIDE CAP_NET_RAW CAP_SETUID CAP_SETGID";
        AmbientCapabilities = "CAP_NET_ADMIN CAP_NET_BIND_SERVICE CAP_SYS_PTRACE CAP_DAC_OVERRIDE CAP_NET_RAW CAP_SETUID CAP_SETGID";
        StateDirectory = "cloudflare-warp";
        RuntimeDirectory = "cloudflare-warp";
        LogsDirectory = "cloudflare-warp";
        Restart = "always";
      };
    };
    environment.etc."udev/rules.d/90-usb-automount.rules".text = ''
      ACTION=="add", SUBSYSTEM=="block", KERNEL=="sd*", ENV{ID_BUS}=="usb", ENV{ID_FS_TYPE}!="", TAG+="systemd", ENV{SYSTEMD_WANTS}+="usb-automount@%k.service"
      ACTION=="remove", SUBSYSTEM=="block", KERNEL=="sd*", TAG+="systemd", ENV{SYSTEMD_WANTS}+="usb-automount-remove@%k.service"
    '';
    systemd.services."usb-automount@" = {
      description = "Mount USB device %i under /run/media";
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${usbAutomount} %i";
      };
    };
    systemd.services."usb-automount-remove@" = {
      description = "Unmount USB device %i from /run/media";
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${usbAutomountRemove} %i";
      };
    };
    # FUTURE: Use /usr after https://github.com/numtide/system-manager/issues/301 resolved
    environment.etc."fonts/nix".source = "${fontEnv}/share/fonts";
    environment.etc."fonts/conf.d/00-nix-fonts.conf".text = ''
      <?xml version="1.0"?>
      <!DOCTYPE fontconfig SYSTEM "fonts.dtd">
      <fontconfig>
        <dir>/etc/fonts/nix</dir>
      </fontconfig>
    '';
    environment.etc."fonts/conf.d/20-defaults.conf".text = ''
      <?xml version="1.0"?>
      <!DOCTYPE fontconfig SYSTEM "fonts.dtd">
      <fontconfig>
        <alias><family>monospace</family><prefer><family>CommitMono Nerd Font</family></prefer></alias>
        <alias><family>sans-serif</family><prefer><family>Inter</family></prefer></alias>
        <alias><family>serif</family><prefer><family>Noto Serif</family></prefer></alias>
      </fontconfig>
    '';
  };
in
{
  inherit config;
  system = systemManager.lib.makeSystemConfig {
    modules = [
      (import ./root.nix args).config
      config
    ];
  };
}
