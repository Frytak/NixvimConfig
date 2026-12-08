{
    description = "Nixvim configuration of Frytak";

    # Consumers should make `nixpkgs`, `home-manager` and `nixvim` follow their
    # own inputs, so the configuration is built from the same release as the
    # system it is installed on.
    inputs = {
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
        flake-parts.url = "github:hercules-ci/flake-parts";

        home-manager = {
            url = "github:nix-community/home-manager/release-26.11";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        nixvim = {
            url = "github:nix-community/nixvim/nixos-26.11";
            inputs.nixpkgs.follows = "nixpkgs";
        };
    };

    outputs = inputs@{ self, flake-parts, nixvim, ... }: flake-parts.lib.mkFlake { inherit inputs; } {
        systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" "x86_64-darwin" ];

        imports = [
            inputs.home-manager.flakeModules.home-manager
        ];

        perSystem = { self', pkgs, system, ... }: {
            # The standalone package gets its own package set; the home module
            # builds with the consumer's `pkgs` instead.
            _module.args.pkgs = import inputs.nixpkgs {
                inherit system;
                # nixpkgs marks the tree-sitter-http luarock (needed by rest.nvim)
                # as unfree, although upstream rest-nvim/tree-sitter-http is MIT.
                config.allowUnfreePredicate = pkg:
                    builtins.elem (inputs.nixpkgs.lib.getName pkg) [ "tree-sitter-http" ];
            };

            packages.default = self.lib.mkNixvim pkgs;

            devShells.default = pkgs.mkShell {
                packages = [ self'.packages.default ];
            };
        };

        flake = {
            # Builds the configured Neovim from the given package set, so its
            # nixpkgs config (unfree policy, overlays) applies.
            lib.mkNixvim = pkgs: nixvim.legacyPackages.${pkgs.stdenv.hostPlatform.system}.makeNixvimWithModule {
                inherit pkgs;
                module = import ./config;
                extraSpecialArgs = { inherit inputs; };
            };

            homeModules.default = import ./nixvimHomeModule.nix self;
        };
    };
}
