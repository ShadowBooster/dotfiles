{
  description = "nixos config flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    sops-nix = {
      url = "github:mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.11";
  };
  outputs =
    { self, nixpkgs, ... }@inputs:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      stablePkgs = import inputs.nixpkgs-stable {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      nixosConfigurations.ShadowBoosterPC = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs stablePkgs; };
        modules = [
          ./hosts/ShadowBoosterPC/configuration.nix
          ./nixosModules/default.nix
        ];
      };

      nixosConfigurations.ShadowBoosterLaptop = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs stablePkgs; };
        modules = [
          ./hosts/ShadowBoosterLaptop/configuration.nix
          ./nixosModules/default.nix
        ];
      };
      homeManagerModules.default = ./homeManagerModules;
    };
}
