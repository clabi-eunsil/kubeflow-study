#!/usr/bin/env bash
set -euo pipefail

CLUSTER_NAME="${CLUSTER_NAME:-kubeflow-study}"

echo "== kubeflow chapter 2: cleanup kind cluster =="
echo "cluster: ${CLUSTER_NAME}"

if ! command -v kind >/dev/null 2>&1; then
  echo "kind is not installed." >&2
  exit 1
fi

if ! kind get clusters | grep -Fxq "${CLUSTER_NAME}"; then
  echo "[skip] kind cluster does not exist: ${CLUSTER_NAME}"
  exit 0
fi

read -r -p "Delete kind cluster '${CLUSTER_NAME}'? Type 'delete' to continue: " answer

if [ "${answer}" != "delete" ]; then
  echo "Canceled."
  exit 0
fi

# Deleting the cluster removes all pods, services, PVCs, and sample resources inside it.
kind delete cluster --name "${CLUSTER_NAME}"

echo
echo "Remaining kind clusters:"
kind get clusters || true
