{
  description = "Sekai Shell for Hyprland";
  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  outputs = { self, nixpkgs }: let
    each = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ];
  in {
    homeManagerModules.default = ./home-manager.nix;
    packages = each (system: let pkgs = nixpkgs.legacyPackages.${system}; in rec {
      sekai-launcher = pkgs.callPackage ./launcher {};
      default = sekai-launcher;
    });
    checks = each (system: let pkgs = nixpkgs.legacyPackages.${system}; in {
      launcher = pkgs.runCommand "sekai-launcher-tests" {
        nativeBuildInputs = [ pkgs.nodejs pkgs.python3 ];
      } ''
        python3 -B ${./launcher}/test_context.py
        node ${./launcher}/test-search.cjs
        test -f ${self.packages.${system}.default.configDir}/shell.qml
        touch "$out"
      '';
    });
  };
}
