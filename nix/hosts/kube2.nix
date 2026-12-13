{ config, pkgs, ... }:
let
  cluster = import ../cluster.nix;
in
{

  networking.hostName = "kube2";


  imports = [ (import ../modules/net.nix "kube2") ];

  networking.firewall.allowedTCPPorts = [
    10250  # kubelet api
  ];

  users.mutableUsers = false;

  users.users.worker = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    password = "worker";
  };


  services.kubernetes = {
    roles = ["node"];

    kubelet.kubeconfig.server = "https://${cluster.masterHostname}:${toString cluster.apiserverPort}";
  };


  virtualisation.vmVariant = {
    virtualisation.memorySize = 4096;
    virtualisation.cores = 2;
    virtualisation.graphics = false;
    virtualisation.forwardPorts = [
      { from = "host"; host.address = "127.0.0.1"; host.port = cluster.nodes.kube2.sshPort; guest.port = 22; }  # ssh
    ];
  };

}
