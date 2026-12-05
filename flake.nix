{
  description = "nixkube homelab";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      nixosConfigurations.vm1 = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ./nix/modules/common.nix
          ./nix/hosts/vm1.nix
        ];
      };

      nixosConfigurations.vm2 = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ./nix/modules/common.nix
          ./nix/hosts/vm2.nix
        ];
      };

      packages.${system}.all-vms = pkgs.linkFarm "all-vms" {
        vm1 = self.nixosConfigurations.vm1.config.system.build.vm;
        vm2 = self.nixosConfigurations.vm2.config.system.build.vm;
      };
    };
}
