self:
{ pkgs, lib, config, ... }:

let
    moduleConfig = config.modules.home.frytak-nixvim;
in

{
    options.modules.home.frytak-nixvim = {
        enable = lib.mkEnableOption "Nixvim configuration of Frytak";

        package = lib.mkOption {
            type = lib.types.package;
            # Built from home-manager's `pkgs` rather than this flake's own
            # package set, so the system's nixpkgs config applies to it.
            default = self.lib.mkNixvim pkgs;
            defaultText = lib.literalExpression "frytak-nixvim.lib.mkNixvim pkgs";
            description = "The Nixvim package to use.";
        };
    };

    config = lib.mkIf moduleConfig.enable {
        home.packages = [ moduleConfig.package ];
    };
}
