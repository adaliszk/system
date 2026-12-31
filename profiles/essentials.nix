{
  pkgs,
  systemManager,
  system,
  ...
}:

let
  systemSwitch = pkgs.writeShellApplication {
    name = "system-switch";
    runtimeInputs = [ systemManager.packages.${system}.default ];
    text = ''system-manager switch --sudo --flake "$@"'';
  };
  systemUpdate = pkgs.writeShellApplication {
    name = "system-update";
    runtimeInputs = with pkgs; [
      git
      nix
      jq
      stow
    ];
    text = ''
      set -euo pipefail
      trap 'exit 130' INT
      REPO="''${SYSTEM_REPO:-https://github.com/adaliszk/system}"
      ROOT="''${SYSTEM_DIR:-$HOME/.system}"

      repo.sync() {
        if [ -d "$ROOT/.git" ]; then
          git -C "$ROOT" pull --ff-only
          return
        fi
        git clone "$REPO" "$ROOT"
      }

      echo "> Checking $ROOT for $REPO state"
      repo.sync

      echo "> Extracting nix profile names"
      mapfile -t PROFILES < <(nix profile list --json | jq -r '.elements | keys[]')

      echo "> Upgrade nix profiles"
      for NAME in "''${PROFILES[@]}"; do
        nix profile upgrade "$NAME" || echo "! failed to upgrade $NAME"
      done

      echo "> Stow configurations"
      for NAME in "''${PROFILES[@]}"; do
        mapfile -t INCLUDES < <(nix eval --json "$ROOT#$NAME" --apply 'p: p.includes or []' 2>/dev/null | jq -r '.[]')
        for CONFIG in "$NAME" "''${INCLUDES[@]}"; do
          [ -d "$ROOT/configs/$CONFIG" ] || continue
          stow --no-folding --defer="." -d "$ROOT/configs" -t "$HOME" -R "$CONFIG"
        done
      done

      SUDO_NOTIFIED=false
      sudo.notify() {
        [ "$SUDO_NOTIFIED" = false ] || return 0
        echo "> Some services are system-scope and need root: you may be prompted for sudo"
        SUDO_NOTIFIED=true
      }
      systemctl.cmd() {
        local scope="$1" service="$2"
        shift 2
        local -a cmd=(systemctl)
        if [ "$scope" = system ]; then
          sudo.notify
          cmd=(sudo "''${cmd[@]}")
        else
          cmd+=(--user)
        fi
        "''${cmd[@]}" "$@" "$service" 2>&1 | systemd-cat -t system-update
      }
      systemctl.check() {
        local scope="$1" service="$2"
        systemctl.cmd "$scope" "$service" is-enabled --quiet || return 1
        systemctl.cmd "$scope" "$service" is-active --quiet || return 1
      }
      systemctl.enable() {
        local scope="$1" service="$2" name="$3"
        echo "> Enabling $service ($name)"
        systemctl.cmd "$scope" "$service" enable --now || echo "! failed to enable $service"
      }

      account.setup() {
        local account="$1" name="$2"
        local rules="$HOME/.nix-profile/share/polkit-1/rules.d/$account.rules"
        echo "> Setting up $account account ($name)"
        sudo.notify
        sudo systemd-sysusers "$(readlink -f "$HOME/.nix-profile/lib/sysusers.d/$account.conf")" || return 1
        if ! id -nG "$(id -un)" | grep -qw "$account"; then
          sudo usermod -aG "$account" "$(id -un)" || return 1
          echo "! log out and back in to use the $account group"
        fi
        [ ! -f "$rules" ] || sudo install -Dm644 "$rules" "/etc/polkit-1/rules.d/$account.rules"
      }

      echo "> Checking optional host requirements"
      for NAME in "''${PROFILES[@]}"; do
        REQUIRES=$(nix eval --json "$ROOT#$NAME" --apply 'p: p.requires or []' 2>/dev/null || echo '[]')
        while IFS= read -r ITEM; do
          PKG=$(echo "$ITEM" | jq -r '.package // empty')
          ACCOUNT=$(echo "$ITEM" | jq -r '.account // empty')
          UNIT=$(echo "$ITEM" | jq -r '.unit // empty')
          SERVICE=$(echo "$ITEM" | jq -r '.service // empty')
          SCOPE=$(echo "$ITEM" | jq -r '.scope // empty')
          if [ -n "$ACCOUNT" ]; then
            account.setup "$ACCOUNT" "$NAME" || echo "! failed to set up $ACCOUNT account"
          fi
          if [ -n "$UNIT" ]; then
            SOURCE=$(readlink -f "$HOME/.nix-profile/lib/systemd/system/$UNIT")
            if [ "$(readlink -f "/etc/systemd/system/$UNIT")" != "$SOURCE" ]; then
              echo "> Linking $UNIT ($NAME)"
              systemctl.cmd system "$SOURCE" link --force || echo "! failed to link $UNIT"
              systemctl.cmd system "$UNIT" try-restart || true
            fi
          fi
          if [ -n "$PKG" ] && command -v pacman >/dev/null 2>&1 && ! pacman -Qi "$PKG" >/dev/null 2>&1; then
            echo "! $NAME needs a host package: pacman -Syu $PKG"
            continue
          fi
          [ -n "$SERVICE" ] || continue
          systemctl.check "$SCOPE" "$SERVICE" && continue
          systemctl.enable "$SCOPE" "$SERVICE" "$NAME"
        done < <(echo "$REQUIRES" | jq -c '.[]')
      done

      echo "> Reload user services"
      if command -v systemctl >/dev/null 2>&1; then
        systemctl --user daemon-reload || true
      fi
    '';
  };
in
pkgs.buildEnv {
  name = "essentials";
  paths = with pkgs; [
    systemManager.packages.${system}.default
    systemSwitch
    systemUpdate
    proto
    direnv
    nix-direnv
    git
    git-lfs
    gh
    forgejo-cli
    jq
    yq-go
  ];
}
