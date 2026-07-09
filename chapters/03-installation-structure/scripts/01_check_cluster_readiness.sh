#!/usr/bin/env bash
set -euo pipefail

echo "== kubeflow chapter 3: cluster readiness check =="

if ! command -v kubectl >/dev/null 2>&1; then
  echo "kubectl is not installed." >&2
  exit 1
fi

echo
echo "== current context =="
kubectl config current-context

echo
echo "== cluster version =="
kubectl version || true

echo
echo "== nodes =="
kubectl get nodes -o wide

echo
echo "== allocatable summary =="
# Allocatable CPU/memory shows whether this cluster is realistic for a full Kubeflow install.
kubectl describe nodes | grep -E 'Name:|Allocatable:|  cpu:|  memory:|  nvidia.com/gpu:' || true

echo
echo "== storage classes =="
kubectl get storageclass || true

echo
echo "== existing Kubeflow-related namespaces =="
kubectl get namespaces | grep -E 'kubeflow|istio|auth|cert-manager|knative|kserve' || echo "No common Kubeflow dependency namespaces found."

echo
echo "== existing Kubeflow-related CRDs =="
kubectl get crd 2>/dev/null | grep -E 'kubeflow|kserve|katib|notebook|pipeline|trainer|spark|istio|cert-manager' || echo "No Kubeflow-related CRDs found yet."

echo
echo "== recent warning events =="
kubectl get events -A --field-selector type=Warning --sort-by=.lastTimestamp 2>/dev/null | tail -n 20 || true
