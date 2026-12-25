final: prev: {
  forgejo-cli = prev.forgejo-cli.overrideAttrs (old: {
    # shortcut: 0.7.0 nushell completion fails to parse `[OWNER]/NAME`, drop this overlay once upstream fixes it
    postInstall = (old.postInstall or "") + ''
      rm $out/share/nushell/vendor/autoload/fj.nu
    '';
  });
}
