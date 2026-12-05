# nixkube

A full Kubernetes cluster declared in Nix. Step one is running it locally on
QEMU VMs
after that, I will use Terraform to deploy the same configs to a cloud provider.

Today: two NixOS VMs (`vm1`, `vm2`) — shared config in `nix/modules/common.nix`,
per-host in `nix/hosts/`. No Kubernetes yet.

```sh
nix run .#nixosConfigurations.vm1.config.system.build.vm  # build + boot one VM
nix build .#all-vms                                       # build both runners
ssh -p 2222 enigma@localhost                              # log in to vm1
ssh -p 2223 enigma@localhost                              # log in to vm2
```

## Roadmap

- [x] Local QEMU VMs
- [ ] Control plane + worker roles via NixOS's native `services.kubernetes`
      ([wiki](https://nixos.wiki/wiki/Kubernetes))
- [ ] Networking between VMs so nodes can actually join
- [ ] Terraform to provision cloud hosts and apply the same configs
