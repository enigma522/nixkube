{
  description = "nixkube homelab";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      mkHost = name: nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ./nix/modules/common.nix
          ./nix/hosts/${name}.nix
        ];
      };
    in
    {
      nixosConfigurations = {
        kube1 = mkHost "kube1";
        kube2 = mkHost "kube2";
      };

      packages.${system} = let
        kube1 = self.nixosConfigurations.kube1.config.system.build.vm;
        kube2 = self.nixosConfigurations.kube2.config.system.build.vm;
      in
      {
        inherit kube1;
        inherit kube2;
        cluster = pkgs.linkFarm "cluster" {

          inherit kube1; 
          inherit kube2;
        
        };
      };

    };
}
