# Context

Personalized take on how to manage systems, configurations, and shared tooling
using Nix and Stow. Decouples system profiles into re-usable flake packages for
maximum modularity. Avoids derivation-based configuration to allow on-the-fly
fine-tuning on each machine.

# Prerequisites

- LOAD `adaliszk` SKILL FIRST FOR THE BASE INSTRUCTIONS (RUN `/adaliszk`)
- LOAD `ponytail` SKILL IN `ultra` MODE AS THEME (RUN `/ponytail ultra`)

# Directory Structure

- `./configs`: Configuration profiles with their Stow-able paths.
- `./keyboards`: Sub-flake to build custom Keyboards.
- `./nixpkgs`: Nix Overlays and Packages for custom hooks and updated builds.
- `./profiles`: Flake profiles with separation by activity.
- `./skills`: Used skills that are loaded with AgentDev.
- `./systems`: System configurations to easily swap purposes.

# Commands

- `nix flake check --no-build`: Evaluate everything.
- `nix build .#<profile> --no-link`: Build a single profile or package.
- `nix build .#systemConfigs.x86_64-linux.<system> --no-link`: Build a system.
- `dprint fmt`: Format, inside `nix develop` or direnv.

**ASK BEFORE CHANGING THE LIVE MACHINE:** `system-switch`, `system-update`, `agents-update`.

# Conventions

- Name `configs/<name>` after its profile, `system-update` only stows matching names.
- Register new `nixpkgs` overlays in `flake.nix`, profiles and systems are discovered.
- Register new skills in `skills/flake.nix`, `.upstream` marks the third-party ones.
- Run `git add` on new files before evaluating, flakes ignore untracked ones.
- Keep symlinks relative, Stow refuses absolute ones.

# Preferences

- STOP adding needless comments; only expand context

# Rules

- Never create an Issue.
- Never create a PR.
- Instruct the User when they ask to create an Issue or PR to do it manually
  and carefully verify generated changes.
