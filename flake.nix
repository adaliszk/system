{
  description = "System Profiles & Configurations by AdaLiszk, btw";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    # shortcut: affine fails to build on newer nixpkgs, drop once upstream fixes it
    nixpkgsAffine.url = "github:nixos/nixpkgs/23bf3288d87fd6d46b0f2ef6e7050b770839f5d6";
    flakeUtils.url = "github:numtide/flake-utils";
    systemManager = {
      url = "github:numtide/system-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    systemGraphics = {
      url = "github:soupglasses/nix-system-graphics";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    jetbrainsPlugins = {
      url = "github:theCapypara/nix-jetbrains-plugins";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agentTools = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    niriSessionManager = {
      url = "github:MTeaHead/niri-session-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    skills = {
      url = "path:./skills";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgsAffine,
      niriSessionManager,
      systemManager,
      systemGraphics,
      flakeUtils,
      jetbrainsPlugins,
      agentTools,
      skills,
      ...
    }:
    flakeUtils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          config.allowUnfree = true;
          inherit system;
          overlays = [
            (import ./nixpkgs/lan-mouse.nix)
            (import ./nixpkgs/llama-turboquant-cpu.nix)
            (import ./nixpkgs/llama-turboquant-rocm.nix)
            (import ./nixpkgs/llama-turboquant-cuda.nix)
            (import ./nixpkgs/codegraph.nix)
            (import ./nixpkgs/dotprompt-cli.nix)
            (import ./nixpkgs/jetbrains-latest.nix)
            (import ./nixpkgs/forgejo-cli.nix)
            (final: prev: { inherit (nixpkgsAffine.legacyPackages.${system}) affine; })
            (final: prev: { inherit (niriSessionManager.packages.${system}) niri-session-manager; })
          ];
        };
        importNix =
          dir: name:
          import (dir + "/${name}.nix") {
            inherit
              pkgs
              system
              systemManager
              systemGraphics
              jetbrainsPlugins
              agentTools
              ;
            skills = skills.packages.${system}.default;
          };
        systemNames = map (pkgs.lib.removeSuffix ".nix") (builtins.attrNames (builtins.readDir ./systems));
        systems = pkgs.lib.genAttrs systemNames (name: (importNix ./systems name).system);
        profileNames = map (pkgs.lib.removeSuffix ".nix") (
          builtins.attrNames (builtins.readDir ./profiles)
        );
        profiles = pkgs.lib.genAttrs profileNames (importNix ./profiles);
      in
      {
        systemConfigs = systems;
        packages = profiles // {
          default = profiles.essentials;
          lan-mouse = pkgs.lan-mouse;
          llama-turboquant-cpu = pkgs.llama-turboquant-cpu;
          llama-turboquant-rocm = pkgs.llama-turboquant-rocm;
          llama-turboquant-cuda = pkgs.llama-turboquant-cuda;
          codegraph = pkgs.codegraph;
          dotprompt-cli = pkgs.dotprompt-cli;
        };
        checks = self.packages.${system};
        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            dprint
            nixfmt
            nufmt
            shfmt
          ];
        };
      }
    )
    // {
      inherit (skills) homeManagerModules;
    };
}
