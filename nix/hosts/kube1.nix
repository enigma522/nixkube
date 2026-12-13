{ config, pkgs, ... }:
let
  cluster = import ../cluster.nix;
in
{

  networking.hostName = "kube1";


  imports = [ (import ../modules/net.nix "kube1") ];
  
  

  networking.firewall.allowedTCPPorts = [
    cluster.apiserverPort  # apiserver
    8888                   # cfssl CA
    10250                  # kubelet api
  ];

  users.mutableUsers = false;

  users.users.master = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    password = "master";
  };


  services.kubernetes = {
    roles = ["master" "node"];

    apiserver.securePort = cluster.apiserverPort;
  };


  virtualisation.vmVariant = {
    virtualisation.memorySize = 4096;
    virtualisation.cores = 2;
    virtualisation.graphics = false;
    virtualisation.forwardPorts = [
      { from = "host"; host.address = "127.0.0.1"; host.port = cluster.nodes.kube1.sshPort; guest.port = 22; }   # ssh
      { from = "host"; host.address = "127.0.0.1"; host.port = cluster.apiserverPort; guest.port = cluster.apiserverPort; }  # kubectl
    ];
  };

}
