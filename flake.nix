{
  description = "Noctalia SDDM theme";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }: let
    systems = [ "x86_64-linux" "aarch64-linux" ];
    forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f system);
  in {
    packages = forAllSystems (system: let
      pkgs = import nixpkgs { inherit system; };
    in {
      noctalia-sddm-theme = pkgs.callPackage ./pkgs/noctalia-sddm-theme {
        src = self;
      };
      default = self.packages.${system}.noctalia-sddm-theme;
    });

    overlays.default = final: prev: {
      noctalia-sddm-theme = self.packages.${final.stdenv.hostPlatform.system}.noctalia-sddm-theme;
    };

    nixosModules.default = import ./module/noctalia-sddm-theme.nix self;
  };
}
