let
  nodes = {
    kube1 = { ip = "192.168.100.2"; mac = "02:ca:fe:f0:0d:01"; sshPort = 2222; };
    kube2 = { ip = "192.168.100.3"; mac = "52:54:00:12:34:02"; sshPort = 2223; };
  };
in
{
  inherit nodes;

  masterHostname = "api.kube";

  masterIP = nodes.kube1.ip;

  apiserverPort = 6443;
}
