# The same module for NixOS and Home Manager; they only differ in where packages go.
packagesPath:
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.freddy-in-space-3;
in
{
  options.programs.freddy-in-space-3 = {
    enable = lib.mkEnableOption "Freddy in Space 3: Chica in Space (2023), with Wine. The game itself is added afterwards, with `freddy-in-space-3 install`";

    gameFolder = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "$HOME/Games/FreddyInSpace3";
      description = "The folder the game and your progress are kept in. null means ~/.local/share/freddy-in-space-3.";
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../package.nix { inherit (cfg) gameFolder; };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { inherit (config.programs.freddy-in-space-3) gameFolder; }";
      description = "The package with the launcher, the app menu entry and the icon.";
    };
  };

  config = lib.mkIf cfg.enable (lib.setAttrByPath packagesPath [ cfg.package ]);
}
