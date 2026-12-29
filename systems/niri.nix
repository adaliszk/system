{
  pkgs,
  systemManager,
  system,
  ...
}@args:

let
  config = {
    nixpkgs.hostPlatform = system;
    environment.systemPackages = with pkgs; [
      tuigreet
      niri
    ];
    # system-manager links no package user units; niri-session starts niri.service
    environment.etc."systemd/user/niri.service".source = "${pkgs.niri}/share/systemd/user/niri.service";
    environment.etc."systemd/user/niri-shutdown.target".source =
      "${pkgs.niri}/share/systemd/user/niri-shutdown.target";
    environment.etc."greetd/config.toml".text = ''
      [terminal]
        vt = 1
      [default_session]
        command = "${pkgs.tuigreet}/bin/tuigreet --remember --time --cmd '${pkgs.niri}/bin/niri-session'"
        user = "greeter"
    '';
    environment.etc."systemd/system/greetd.service.d/tty.conf".text = ''
      [Service]
      Type=idle
      StandardInput=tty
      StandardOutput=tty
      StandardError=journal
      TTYReset=true
      TTYVHangup=true
      TTYVTDisallocate=true
    '';
  };
in
{
  inherit config;
  system = systemManager.lib.makeSystemConfig {
    modules = [
      (import ./root.nix args).config
      (import ./minimal.nix args).config
      (import ./desktop.nix args).config
      config
    ];
  };
}
