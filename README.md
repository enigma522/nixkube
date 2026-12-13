# nixkube

This is a full Kubernetes cluster declared in Nix. Step one is running it locally on
QEMU VMs after that, I will use Terraform to deploy the same configs to a cloud provider.

## Requirements

Nix with flakes enabled.

```sh
nix run .#kube1                  # terminal 1: control plane + node ("master")
nix run .#kube2                  # terminal 2: worker ("worker")

# This is better
./up.sh                          # you can run the full cluser with this bash script
```

The two VMs share an L2 segment via QEMU's multicast socket netdev, so they can
reach each other even though they are booted independently. 

| host  | node   | cluster IP       | ssh                              |
| ----- | ------ | ---------------- | -------------------------------- |
| kube1 | master | `192.168.100.2` | `ssh -p 2222 master@localhost`   |
| kube2 | worker | `192.168.100.3` | `ssh -p 2223 worker@localhost`   |

> Passwords match the usernames.

## Connect kubectl from the host to the cluster

```sh
# on master
sudo env KUBECONFIG=/etc/kubernetes/cluster-admin.kubeconfig \
  kubectl config view --raw --flatten -o json > /tmp/kubeconfig.json
KUBECONFIG=/tmp/kubeconfig.json kubectl config set-cluster local \
  --server=https://127.0.0.1:6443 --tls-server-name=api.kube

# on the host
scp -P 2222 master@localhost:/tmp/kubeconfig.json ~/.kube/config
```


## Joining the worker (Manually)

`easyCerts` has no auto-join, so the worker stays `NotReady` until it is handed
the master's cfssl API token once:

```sh
# on master
sudo cat /var/lib/kubernetes/secrets/apitoken.secret

# on worker
echo <token> | sudo nixos-kubernetes-node-join
```

> This is the secret that lets a node ask the master's CA to sign certificates for it (the certs every Kubernetes component uses to talk to the others)

That installs the token, restarts `certmgr`, waits for the kubelet and
kube-proxy certs to be issued by the master, then restarts both services.

### Verify with kubelet
```sh
kubectl get nodes
NAME    STATUS   ROLES    AGE   VERSION
kube1   Ready    <none>   42m   v1.37.2
kube2   Ready    <none>   28m   v1.37.2
```

## Roadmap

- [x] Local QEMU VMs
- [x] Control plane + worker roles via NixOS's native `services.kubernetes`
      ([wiki](https://nixos.wiki/wiki/Kubernetes))
- [x] Networking between VMs so nodes can actually join
- [x] A second host (worker)
- [ ] Terraform to provision cloud hosts and apply the same configs
