{ pkgs, ... }:

let
  unit = name: text: pkgs.writeTextDir "lib/systemd/system/${name}" text;
  nordvpnService = unit "nordvpnd.service" ''
    [Unit]
    Description=NordVPN daemon.
    Requires=nordvpnd.socket
    After=network-online.target nordvpnd.socket
    Wants=network-online.target

    [Service]
    ExecStart=${pkgs.nordvpn}/bin/nordvpnd --hosts-readonly
    User=nordvpn
    Group=nordvpn
    AmbientCapabilities=CAP_NET_ADMIN CAP_NET_RAW
    CapabilityBoundingSet=CAP_NET_ADMIN CAP_NET_RAW
    DeviceAllow=/dev/net/tun rw
    KillMode=process
    NoNewPrivileges=yes
    NonBlocking=true
    ProtectControlGroups=true
    ProtectSystem=strict
    ReadWritePaths=/tmp/
    Restart=on-failure
    RestartSec=5
    RestrictAddressFamilies=AF_INET AF_INET6 AF_NETLINK AF_UNIX
    RestrictNamespaces=yes
    RuntimeDirectory=nordvpn
    RuntimeDirectoryMode=0750
    StateDirectory=nordvpn
    StateDirectoryMode=0750
    WorkingDirectory=/var/lib/nordvpn

    [Install]
    WantedBy=default.target
  '';
  nordvpnSocket = unit "nordvpnd.socket" ''
    [Unit]
    Description=NordVPN Daemon Socket
    PartOf=nordvpnd.service

    [Socket]
    ListenStream=/run/nordvpn/nordvpnd.sock
    DirectoryMode=0750
    NoDelay=true
    SocketUser=nordvpn
    SocketGroup=nordvpn
    SocketMode=0660

    [Install]
    WantedBy=sockets.target
  '';
  nordvpnSysusers = pkgs.writeTextDir "lib/sysusers.d/nordvpn.conf" ''
    u nordvpn - "NordVPN daemon"
  '';
  nordvpnPolkit = pkgs.writeTextDir "share/polkit-1/rules.d/nordvpn.rules" ''
    polkit.addRule(function(action, subject) {
      if (action.id == "org.freedesktop.resolve1.set-dns-servers" && subject.isInGroup("nordvpn"))
        return polkit.Result.YES;
    });
  '';
in
pkgs.buildEnv {
  name = "privacy";
  paths = with pkgs; [
    cloudflare-warp
    nordvpn
    nordvpnService
    nordvpnSocket
    nordvpnSysusers
    nordvpnPolkit
  ];
} // {
  requires = [
    { unit = "warp-svc.service"; service = "warp-svc"; scope = "system"; }
    { account = "nordvpn"; }
    { unit = "nordvpnd.socket"; service = "nordvpnd.socket"; scope = "system"; }
    { unit = "nordvpnd.service"; service = "nordvpnd"; scope = "system"; }
  ];
}
