{
  pkgs,
  jetbrainsPlugins,
  ...
}:

let
  rustrover = jetbrainsPlugins.lib.buildIdeWithPlugins pkgs pkgs.rust-rover [
    "net.codestats.plugin.atom.intellij"
    "com.chylex.intellij.inspectionlens"
    "com.clutcher.comments_highlighter"
    "indent-rainbow.indent-rainbow"
    "lermitage.intellij.extra.icons"
  ];
in
pkgs.buildEnv {
  name = "rustdev";
  paths = with pkgs; [
    rustrover
    rustc
    cargo
    clippy
    rustfmt
    rust-analyzer
  ];
}
