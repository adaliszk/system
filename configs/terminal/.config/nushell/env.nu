# See https://www.nushell.sh/book/configuration.html

# Nix Profiles
$env.path ++= ["~/.nix-profile/bin"]
$env.path ++= ["/nix/var/nix/profiles/default/bin"]

# Local Scripts
$env.path ++= ["~/.local/bin"]

# Jetbrains Toolbox
$env.path ++= ["~/.local/share/JetBrains/Toolbox/scripts"]

# Proto Tools
$env.path ++= ["~/.proto/shims", "~/.proto/bin"]

# Rendering Configs
$env.QT_QPA_PLATFORM = "wayland"
$env.QT_QUICK_BACKEND = "software"
$env.QSG_RHI_BACKEND = "vulkan"
$env.__EGL_VENDOR_LIBRARY_DIRS = ($env.HOME | path join ".nix-profile/share/glvnd/egl_vendor.d")

# Defaults
$env.EDITOR = "nvim"
