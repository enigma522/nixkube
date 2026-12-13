#!/usr/bin/env bash
set -euo pipefail


nix build .#cluster


mkdir -p .vm-state

trap 'kill 0' EXIT

NIX_DISK_IMAGE=.vm-state/kube1.qcow2 ./result/kube1/bin/run-kube1-vm &
NIX_DISK_IMAGE=.vm-state/kube2.qcow2 ./result/kube2/bin/run-kube2-vm &

wait
