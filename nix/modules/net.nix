node: {...}:
let
  cluster = import ../cluster.nix;
in
{


  networking.interfaces.eth1.ipv4.addresses = [{
    address = cluster.nodes.${node}.ip;
    prefixLength = 24;
  }];
 


  virtualisation.vmVariant.virtualisation = {
    qemu.options = [
      "-netdev socket,id=net1,mcast=230.0.0.1:1234,localaddr=127.0.0.1"
      "-device virtio-net-pci,netdev=net1,mac=${cluster.nodes.${node}.mac}"
    ];
  };
}
