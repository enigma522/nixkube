{
  description = "nixkube homelab";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      forAllSystems = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ];
      mkHost = system: name: nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ./nix/modules/common.nix
          ./nix/hosts/${name}.nix
        ];
      };
    in
    {
      nixosConfigurations = forAllSystems (system: {
        kube1 = mkHost system "kube1";
        kube2 = mkHost system "kube2";
      });

      packages = forAllSystems (system: let
        pkgs = nixpkgs.legacyPackages.${system};
        kube1 = self.nixosConfigurations.${system}.kube1.config.system.build.vm;
        kube2 = self.nixosConfigurations.${system}.kube2.config.system.build.vm;
      in
      {
        inherit kube1;
        inherit kube2;
        cluster = pkgs.linkFarm "cluster" {

          inherit kube1; 
          inherit kube2;

        };
      });

    };
}
