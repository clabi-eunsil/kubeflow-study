#!/usr/bin/env bash
set -euo pipefail

CLUSTER_NAME="${CLUSTER_NAME:-kubeflow-study}"

echo "== kubeflow chapter 2: create kind cluster =="
echo "cluster: ${CLUSTER_NAME}"

if ! command -v kind >/dev/null 2>&1; then
  echo "kind is not installed. Check references.md and install kind first." >&2
  exit 1
fi

if ! command -v kubectl >/dev/null 2>&1; then
  echo "kubectl is not installed. Check references.md and install kubectl first." >&2
  exit 1
fi

if kind get clusters | grep -Fxq "${CLUSTER_NAME}"; then
  echo "[skip] kind cluster already exists: ${CLUSTER_NAME}"
else
  # A single-node cluster is enough for Chapter 2. Later Kubeflow install work may need more resources.
  kind create cluster --name "${CLUSTER_NAME}"
fi

kubectl config use-context "kind-${CLUSTER_NAME}"

echo
echo "== cluster info =="
kubectl cluster-info

echo
echo "== nodes =="
kubectl get nodes -o wide

echo
echo "Next: bash scripts/03_inspect_cluster.sh"
