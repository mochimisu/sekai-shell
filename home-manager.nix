{ config, lib, pkgs, ... }:
let
  cfg = config.programs.sekai-shell.launcher;
  configDir = "${config.xdg.configHome}/quickshell/phone-launcher";
  launcher = pkgs.callPackage ./launcher {
    configPath = configDir;
    hyprland = cfg.hyprland;
    inherit (cfg) wallpaperPackage;
  };
in {
  options.programs.sekai-shell.launcher = {
    enable = lib.mkEnableOption "the Sekai phone launcher";
    hyprland = lib.mkPackageOption pkgs "hyprland" {};
    wallpaperPackage = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default = null;
      description = "Optional package providing skwd-helm.";
    };
    package = lib.mkOption {
      type = lib.types.package;
      readOnly = true;
      default = launcher;
      description = "Configured launcher executable for compositor bindings.";
    };
  };
  config = lib.mkIf cfg.enable {
    home.packages = [ launcher ];
    xdg.configFile = lib.mapAttrs' (name: source:
      lib.nameValuePair "quickshell/phone-launcher/${name}" { inherit source; }
    ) launcher.files;
    systemd.user.services.sekai-launcher = {
      Unit = {
        Description = "Persistent phone launcher";
        After = ["graphical-session-pre.target"];
        PartOf = ["graphical-session.target"];
      };
      Service = {
        ExecStart = "${launcher.quickshell} -n -p ${lib.escapeShellArg configDir}";
        # Desktop apps launched from the phone can inherit this cgroup.
        # A launcher-only restart must not terminate those applications.
        KillMode = "process";
        Restart = "on-failure";
        RestartSec = 1;
      };
      Install.WantedBy = ["graphical-session.target"];
    };
  };
}
