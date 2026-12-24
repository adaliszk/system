{ pkgs, ... }:

let
  usbMountDispatch = pkgs.writeShellApplication {
    name = "usb-mount-dispatch";
    runtimeInputs = [ pkgs.lua5_4 ];
    text = ''
      event="$1"
      mount_path="$2"
      [ "$event" = device_mounted ] || exit 0
      for hook in "$HOME"/.config/usb-mount.d/*.lua; do
        [ -e "$hook" ] || continue
        lua "$hook" "$mount_path"
      done
    '';
  };
in
pkgs.buildEnv {
  name = "photographer";
  paths = [
    pkgs.darktable
    pkgs.exiftool
    pkgs.libnotify
    pkgs.udiskie
    usbMountDispatch
  ];
} // {
  # host packages + services system-update checks/enables for (see README)
  requires = [
    { package = "udisks2"; service = "udisks2"; scope = "system"; }
  ];
}
