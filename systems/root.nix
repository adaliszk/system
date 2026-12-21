{
  pkgs,
  systemManager,
  system,
  ...
}:

let
  config = {
    system-manager.allowAnyDistro = true;
    nixpkgs.hostPlatform = system;
    nix.settings.trusted-users = "root @wheel";
    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    environment.systemPackages = with pkgs; [
      openssh
    ];
    environment.etc."systemd/resolved.conf.d/dns.conf".text = ''
      [Resolve]
      DNS=1.1.1.1
      FallbackDNS=8.8.8.8
    '';
  };
in
{
  inherit config;
  system = systemManager.lib.makeSystemConfig {
    modules = [ config ];
  };
}
