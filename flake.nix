{
  description = "NixVim-based Neovim configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    packages = {
      url = "github:viicslen-nix/packages";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      # Track the unstable branch to match nixpkgs (nixos-unstable / 26.11); the
      # nixos-26.05 branch's nixos-render-docs patch doesn't apply to 26.11.
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mcphub-nvim = {
      url = "github:ravitemer/mcphub.nvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs @ {
    flake-parts,
    nixvim,
    ...
  }:
    flake-parts.lib.mkFlake {inherit inputs;} {
      imports = [
        inputs.treefmt-nix.flakeModule
        ./apps.nix
      ];

      systems = ["x86_64-linux"];

      perSystem = {
        pkgs,
        system,
        ...
      }: let
        pkgsUnfree = import inputs.nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
        sharedPackages = inputs.packages.packages.${system};
        laravel-nvim = sharedPackages.nvim.laravel-nvim;
        worktrees-nvim = sharedPackages.nvim.worktrees-nvim;
        neotest-pest = sharedPackages.nvim.neotest-pest;
        tabnv-nvim = sharedPackages.nvim.tabnv-nvim;
        mcp-hub = sharedPackages.nvim.mcp-hub;
        mcphub-nvim = inputs.mcphub-nvim.packages.${system}.default;
        phpantom-lsp = sharedPackages.php.phpantom-lsp;
        pun = sharedPackages.php.pun;
        laravel-lsp = sharedPackages.laravel.lsp;
      in {
        # Default package is the configured Neovim
        packages = {
          default = nixvim.legacyPackages.${system}.makeNixvimWithModule {
            pkgs = pkgsUnfree;
            module = ./config;
            extraSpecialArgs = {
              inherit laravel-nvim worktrees-nvim neotest-pest tabnv-nvim mcphub-nvim mcp-hub phpantom-lsp pun laravel-lsp;
            };
          };

          # Expose custom packages
          inherit laravel-nvim worktrees-nvim neotest-pest tabnv-nvim mcphub-nvim mcp-hub phpantom-lsp pun laravel-lsp;
        };

        treefmt.imports = [./treefmt.nix];

        # treefmt runs `statix fix`, which silently skips unfixable lints like W20.
        checks.statix = pkgs.runCommandLocal "statix-check" {} ''
          ${pkgs.lib.getExe pkgs.statix} check ${./.} && touch $out
        '';

        # Development shell
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            nix-output-monitor
            alejandra
          ];
          shellHook = ''
            echo "NixVim development shell"
            echo "Use 'nom build' or 'nom run' for better build output"
          '';
        };
      };
    };
}
