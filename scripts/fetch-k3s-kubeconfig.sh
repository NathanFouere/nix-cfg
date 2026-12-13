#!/usr/bin/env bash

# Vibecoded :-(
# Fetch the k3s kubeconfig from thinkcentre-1 (k3s server) and set local ~/.kube/config

THINKCENTRE_HOST="admin@thinkcentre-1"
KUBECONFIG_LOCAL_PATH="$HOME/.kube/config"
KUBECONFIG_PATH="/etc/rancher/k3s/k3s.yaml"

mkdir -p "$HOME/.kube"

echo "Copying k3s.yaml from $THINKCENTRE_HOST..."
ssh "$THINKCENTRE_HOST" "sudo cat $KUBECONFIG_PATH" > "$KUBECONFIG_LOCAL_PATH"

# The kubeconfig keeps server: https://127.0.0.1:6443, the API is reached through the
# k3s-api-tunnel user service (cf . modules/system/normal/k8s-management.nix)

chmod 600 "$KUBECONFIG_LOCAL_PATH"

echo "Kubeconfig saved to $KUBECONFIG_LOCAL_PATH"
