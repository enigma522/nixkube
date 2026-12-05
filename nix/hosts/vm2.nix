{ config, pkgs, ... }:

{
  networking.hostName = "vm2";

  virtualisation.vmVariant = {
    virtualisation.memorySize = 2048;
    virtualisation.cores = 2;
    virtualisation.graphics = false;
    virtualisation.forwardPorts = [
      { from = "host"; host.port = 2223; guest.port = 22; }
    ];
  };
}

