{ pkgs, lib, hyprland, wallpaperPackage ? null, configPath ? null }:
let
  # An absent provider yields a neutral header; no global Skwd dependency.
  skwd = if wallpaperPackage == null then "" else "${wallpaperPackage}/bin/skwd-helm";
  configDir = if configPath != null then configPath else pkgs.linkFarm "sekai-launcher-qml"
    (lib.mapAttrsToList (name: path: { inherit name path; }) files);
  context = pkgs.writeScript "sekai-launcher-context" ("#!${pkgs.python3}/bin/python3\n" + builtins.replaceStrings
    ["@hyprctl@" "@skwd@"]
    ["${hyprland}/bin/hyprctl" skwd]
    (builtins.readFile ./context.py));
  quickshell = pkgs.writeShellScript "sekai-quickshell" ''
    export QML_IMPORT_PATH="${pkgs.qt6.qtmultimedia}/lib/qt-6/qml''${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"
    export QT_PLUGIN_PATH="${pkgs.qt6.qtmultimedia}/lib/qt-6/plugins''${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH}"
    # Qt's basic loop advances animations on a ~16 ms timer even on high-Hz outputs.
    # Keep explicit software-renderer/user overrides; do not force a refresh rate.
    if [ "''${QT_QUICK_BACKEND:-}" != software ]; then
      # Use elapsed time so 120/175 Hz output changes preserve animation duration.
      export QSG_USE_SIMPLE_ANIMATION_DRIVER="''${QSG_USE_SIMPLE_ANIMATION_DRIVER:-1}"
      export QSG_RENDER_LOOP="''${QSG_RENDER_LOOP:-threaded}"
    fi
    exec ${pkgs.quickshell}/bin/qs "$@"
  '';
  launcher = pkgs.writeShellScriptBin "sekai-launcher" (builtins.replaceStrings
    ["@qs@" "@flock@" "@config@" "@sleep@"]
    ["${quickshell}" "${pkgs.util-linux}/bin/flock" (lib.escapeShellArg configDir) "${pkgs.coreutils}/bin/sleep"]
    (builtins.readFile ./launcher.sh));
  files = {
    "Search.js" = ./Search.js;
    "Status.qml" = ./Status.qml;
    "HomeControls.qml" = ./HomeControls.qml;
    "shell.qml" = pkgs.replaceVars ./shell.qml {inherit context;};
    "Presentation.qml" = ./Presentation.qml;
    "Phone.qml" = ./Phone.qml;
    "AppDetail.qml" = ./AppDetail.qml;
  };
in launcher.overrideAttrs (old: {
  passthru = (old.passthru or {}) // { inherit files quickshell configDir; };
  meta.mainProgram = "sekai-launcher";
})
