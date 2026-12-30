{
  description = "Freddy in Space 3: Chica in Space (2023), on today's Linux";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (pkgs: rec {
        freddy-in-space-3 = pkgs.callPackage ./package.nix { };
        default = freddy-in-space-3;
      });

      overlays.default = final: _prev: {
        freddy-in-space-3 = final.callPackage ./package.nix { };
      };

      # programs.freddy-in-space-3.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks = forAll (pkgs: {
        build = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./freddy-in-space-3} ${./make-zip}
          touch $out
        '';
      });
    };
}
