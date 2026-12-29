# Sekai Shell

Run the launcher from a Hyprland session with `nix run .`. Run the offline
geometry and search checks with `nix flake check`. For managed installations
import `homeManagerModules.default`, enable `programs.sekai-shell.launcher.enable`
and bind `sekai-launcher` to a shortcut. Set `launcher.wallpaperPackage` to a
package providing skwd-helm to follow the wallpaper.

The persistent `sekai-launcher.service` starts hidden with the graphical session.
The launcher command toggles the same instance through IPC; other Rofi
menus are unchanged. `KillMode=process` preserves applications launched from the
phone during a launcher-only restart. Files, wrapper and unit are Nix-store owned;
there is no workspace script or runtime keybinding override to maintain.

Each show resolves the current pointer output, accounting for scale, rotation and
negative coordinates. A canceled/superseded context query cannot reopen an old
request. Outside dismissal consumes both press and release; reopening cancels an
in-progress close. Search ranks exact names before prefixes, metadata and fuzzy
matches. Escape returns from search, then closes from home.

The header follows the selected output's current image/video. Its separate muted
video decoder pauses while hidden. Text stays outside the 3× media/mask texture.
`SEKAI_LAUNCHER_FLAT=1` removes perspective and entrance motion; it does **not**
remove QtMultimedia or the mask effect and is not a software-renderer compatibility
mode. Nested desktop enablement is guarded pending renderer and lifecycle testing.

The optional tests in `tests/` cover early input and live frame pacing.
Use a private display for input tests.
