# Nix Profiles
export PATH="$HOME/.local/bin:$HOME/.nix-profile/bin:/nix/var/nix/profiles/default/bin:$PATH";
export XDG_DATA_DIRS="$HOME/.nix-profile/share:$XDG_DATA_DIRS"

# JetBrains Toolbox
export PATH="$PATH:$HOME/.local/share/JetBrains/Toolbox/scripts"

# Prefer Wayland for QT applications, falling back to XCB for apps that
# don't support the native Wayland platform plugin (e.g. DaVinci Resolve).
export QT_QPA_PLATFORM="wayland;xcb"
