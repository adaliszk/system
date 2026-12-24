{ pkgs, ... }:
with pkgs;

let
  zenFox = wrapFirefox firefox-esr-unwrapped {
    extraPolicies = {
      DisableTelemetry = true;
      PasswordManagerEnabled = false;
      ExtensionSettings = {
        "uBlock0@raymondhill.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "force_installed";
        };
        "addon@darkreader.org" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/darkreader/latest.xpi";
          installation_mode = "force_installed";
        };
        "{78a5c5f7-7289-43c2-b420-3197d7a7557c}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/matte-black-spring-green/latest.xpi";
          installation_mode = "force_installed";
        };
        "{c01b4916-eb9f-403d-9931-9d7cb152c729}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/matte-black-blue/latest.xpi";
          installation_mode = "force_installed";
        };
        "{f2b832a9-f0f5-4532-934c-74b25eb23fb9}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/matte-black-v1/latest.xpi";
          installation_mode = "force_installed";
        };
        "passff@invicem.pro" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/passff/latest.xpi";
          installation_mode = "force_installed";
        };
        "knockoff@knockoff.shopping" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/knockoff-amazon-brand-filter/latest.xpi";
          installation_mode = "force_installed";
        };
      };
    };
    extraPrefs = ''
      defaultPref("browser.startup.page", 3); // Restore Session
      lockPref("browser.startup.homepage", "about:blank");
      lockPref("extensions.activeThemeID", "{78a5c5f7-7289-43c2-b420-3197d7a7557c}");
      lockPref("signon.rememberSignons", false);
      defaultPref("sidebar.revamp", true);
      defaultPref("sidebar.verticalTabs", true);
      defaultPref("sidebar.visibility", "expand-on-hover");
      defaultPref("sidebar.main.tools", "bookmarks");
      defaultPref("browser.download.alwaysOpenPanel", true);
      defaultPref("browser.tabs.inTitlebar", 0); // No CSD window buttons
      defaultPref("layers.acceleration.force-enabled", true);
      defaultPref("gfx.webrender.all", true);
      defaultPref("gfx.canvas.accelerated.force-enabled", true);
    '';
  };
in
buildEnv {
  name = "browser";
  paths = [
    zenFox
  ];
}
