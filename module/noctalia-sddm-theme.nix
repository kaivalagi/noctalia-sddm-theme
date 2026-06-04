self: { lib, config, pkgs, ... }:

let
  cfg = config.programs.noctalia-sddm;
  themePkg = self.packages.${pkgs.system}.noctalia-sddm-theme;
  stateDir = "/var/lib/noctalia-sddm";
  themeDir = "${themePkg}/share/sddm/themes/noctalia";
in {
  options.programs.noctalia-sddm = {
    enable = lib.mkEnableOption "Noctalia SDDM theme";

    enableColorSync = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable Noctalia-Shell color sync support (makes theme.conf writable)";
    };

    enableWallpaperSync = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable wallpaper sync support (makes Assets/background.png writable)";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ themePkg ];

    services.displayManager.sddm = {
      enable = true;
      theme = "noctalia";
      extraPackages = [ themePkg ];
    };

    systemd.tmpfiles.rules = [
      "d ${stateDir} 0755 root root -"
      "d ${stateDir}/Assets 0755 root root -"
      "C ${stateDir}/theme.conf 0644 root root - ${themeDir}/theme.conf"
      "C ${stateDir}/Assets/background.png 0644 root root - ${themeDir}/Assets/background.png"
      "C ${stateDir}/theme.template.conf 0644 root root - ${themeDir}/theme.template.conf"
      "L+ ${stateDir}/sync-shell-wallpaper.sh - - - - ${themeDir}/sync-shell-wallpaper.sh"
    ] ++ lib.optionals cfg.enableColorSync [
      "C ${stateDir}/theme.conf 0666 root root - ${themeDir}/theme.conf"
    ] ++ lib.optionals cfg.enableWallpaperSync [
      "C ${stateDir}/Assets/background.png 0666 root root - ${themeDir}/Assets/background.png"
    ];
  };
}
