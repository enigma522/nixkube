{ config, pkgs, ... }:
let
  cluster = import ../cluster.nix;
in
{

  system.stateVersion = "26.11";

  networking.extraHosts = "${cluster.masterIP} ${cluster.masterHostname}";

  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = true;
  };


  environment.systemPackages = with pkgs; [
    net-tools
    kompose
    kubectl
    kubernetes
  ];


  services.kubernetes = {
    masterAddress = cluster.masterHostname;
    apiserverAddress = "https://${cluster.masterHostname}:${toString cluster.apiserverPort}";
    easyCerts = true;

    addons.dns.enable = true;

    kubelet.extraOpts = "--fail-swap-on=false";
  };

  
}
