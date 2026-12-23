final: prev:
let
  mkVersion =
    pname:
    {
      version,
      buildNumber,
      urls,
    }:
    prev.${pname}.overrideAttrs (old: {
      inherit version;
      src = final.fetchurl (
        urls.${final.stdenv.hostPlatform.system}
          or (throw "jetbrains-latest: unsupported system for ${pname}: ${final.stdenv.hostPlatform.system}")
      );
      passthru = (old.passthru or { }) // {
        inherit buildNumber;
      };
      # Appends to the bundled vmoptions file the builder already located in
      # $vmopts_file; native Wayland, and drop the IDE's own window buttons.
      postPatch = old.postPatch + ''
        printf '%s\n' \
          -Dawt.toolkit.name=WLToolkit \
          -Dsun.awt.wl.WindowDecorationStyle=server \
          -Dide.linux.hide.native.title=false \
          -Xmx4096m >> $vmopts_file
      '';
    });
in
{
  # nixpkgs lags a patch release or two behind JetBrains' own releases; pin
  # straight to the latest patch until nixpkgs catches up. Check for newer
  # ones at https://data.services.jetbrains.com/products/releases?code=<CODE>&latest=true&type=release
  webstorm = mkVersion "webstorm" {
    version = "2026.3.2";
    buildNumber = "263.9005.87";
    urls = {
      x86_64-linux = {
        url = "https://download.jetbrains.com/webstorm/WebStorm-2026.3.2.tar.gz";
        hash = "sha256-OuPdWHrbqPHEDyNN7JLGAUZIrVtv2i7buvg7ZT4sfpk=";
      };
      aarch64-linux = {
        url = "https://download.jetbrains.com/webstorm/WebStorm-2026.3.2-aarch64.tar.gz";
        hash = "sha256-h9Nrehrw6zLyei5RRc4ipcl6nDec/9EybtVuVdKiWZc=";
      };
      aarch64-darwin = {
        url = "https://download.jetbrains.com/webstorm/WebStorm-2026.3.2-aarch64.dmg";
        hash = "sha256-k6L8V2K7zayDnoPvm9X9fXoh0+4gPczqZXZQnGu9vLI=";
      };
    };
  };

  phpstorm = mkVersion "phpstorm" {
    version = "2026.3.2";
    buildNumber = "263.9005.83";
    urls = {
      x86_64-linux = {
        url = "https://download.jetbrains.com/webide/PhpStorm-2026.3.2.tar.gz";
        hash = "sha256-1u9kbBP+2mKR+OENxP2RJpUcGmYQYxkbxmzxiRPPo+0=";
      };
      aarch64-linux = {
        url = "https://download.jetbrains.com/webide/PhpStorm-2026.3.2-aarch64.tar.gz";
        hash = "sha256-r2JCAdw6WbOOniQ7uHVcDV8tJw/ajfchlv8i3lkHM9s=";
      };
      aarch64-darwin = {
        url = "https://download.jetbrains.com/webide/PhpStorm-2026.3.2-aarch64.dmg";
        hash = "sha256-cGdoBouvLhPfx1p0QIoFSHNMUwWkAql44IdF37P2Ezw=";
      };
    };
  };

  intellij-idea = mkVersion "intellij-idea" {
    version = "2026.3.2";
    buildNumber = "263.9005.84";
    urls = {
      x86_64-linux = {
        url = "https://download.jetbrains.com/idea/ideaIU-2026.3.2.tar.gz";
        hash = "sha256-wZRhZZ3AfsWBy05DuK0YSaQkK9kLV0OVGHdIzB6HkHA=";
      };
      aarch64-linux = {
        url = "https://download.jetbrains.com/idea/ideaIU-2026.3.2-aarch64.tar.gz";
        hash = "sha256-SrRm2KZW13CY5hSFRfcOA6YnlN81ZRIAOwO3PYYg1qQ=";
      };
      aarch64-darwin = {
        url = "https://download.jetbrains.com/idea/ideaIU-2026.3.2-aarch64.dmg";
        hash = "sha256-8K21j8+b8RX41cBmaE206EBYsIQFXo0+cFj9bNonYbo=";
      };
    };
  };

  rust-rover = mkVersion "rust-rover" {
    version = "2026.3.3";
    buildNumber = "263.9005.96";
    urls = {
      x86_64-linux = {
        url = "https://download.jetbrains.com/rustrover/RustRover-2026.3.3.tar.gz";
        hash = "sha256-WNL3M5/N8V1aP+RkGTZKrfeBLpUae4gizKBHs278B5I=";
      };
      aarch64-linux = {
        url = "https://download.jetbrains.com/rustrover/RustRover-2026.3.3-aarch64.tar.gz";
        hash = "sha256-mBN2oO5V+iilessVaCNx3bG01EOtdXEmLMp1I1I5bBc=";
      };
      aarch64-darwin = {
        url = "https://download.jetbrains.com/rustrover/RustRover-2026.3.3-aarch64.dmg";
        hash = "sha256-LeCZ8KsIWunOAwb2kPq9ZiXLrF8LbBTpRZaWNOKX/rw=";
      };
    };
  };

  dataspell = mkVersion "dataspell" {
    version = "2026.1.3.3";
    buildNumber = "261.27258.215";
    urls = {
      x86_64-linux = {
        url = "https://download.jetbrains.com/python/dataspell-2026.1.3.3.tar.gz";
        hash = "sha256-sYJep0QZTu8cVQ494eoZZHyVtB+oceDHrup87JOfrWY=";
      };
      aarch64-linux = {
        url = "https://download.jetbrains.com/python/dataspell-2026.1.3.3-aarch64.tar.gz";
        hash = "sha256-ZfvkrmEV0XATc8xz+PxibO4e0VFiQCWOTCvLfjNlOB0=";
      };
      aarch64-darwin = {
        url = "https://download.jetbrains.com/python/dataspell-2026.1.3.3-aarch64.dmg";
        hash = "sha256-HpXdNyWGnkSX8fZnrRpdV1kghxzGTbLXI7WBH9xb2Vs=";
      };
    };
  };
}
