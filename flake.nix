{
  description = "NixOS config flake";

  inputs = {
    private = {
      url = "git+ssh://git@github.com/rafal11ck/nix-private.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixpkgs = {
      url = "github:nixos/nixpkgs/nixos-unstable";
    };

    nixpkgs-stable = {
      url = "github:nixos/nixpkgs/nixos-26.11";
    };

    # TODO: drop once https://github.com/NixOS/nixpkgs/pull/589125 reaches nixos-unstable
    nixpkgs-t3code = {
      url = "github:nixos/nixpkgs?ref=refs/pull/589125/head";
    };

    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-alien = {
      url = "github:thiagokokada/nix-alien";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dms-plugin-registry = {
      url = "github:AvengeMedia/dms-plugin-registry";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    kokoro-tts = {
      url = "github:rafal11ck/kokoro-tts";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    audiocpp = {
      url = "github:0xShug0/audio.cpp";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sd-audiocpp = {
      url = "github:rafal11ck/sd-audiocpp";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };

  outputs =
    {
      nixpkgs,
      ...
    }@inputs:
    let
      system = "x86_64-linux";

      lib' = import ./lib { inherit inputs; };

      hosts = import ./hosts {
        inherit lib';
      };
    in
    {
      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt-tree;

      nixosConfigurations = hosts;

      checks.${system} = builtins.mapAttrs (_: host: host.config.system.build.toplevel) (
        nixpkgs.lib.filterAttrs (name: _: name != "local-hardware-config") hosts
      );
    };

  nixConfig = {
    extra-substituters = [
      "https://guibou.cachix.org/"
    ];

    extra-trusted-public-keys = [
      "guibou.cachix.org-1:GcGQvWEyTx8t0KfQac05E1mrlPNHqs5fGMExiN9/pbM="
    ];
  };
}
