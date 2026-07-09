#!/usr/bin/env bash
set -euo pipefail

echo "== kubeflow chapter 2: inspect cluster =="

if ! command -v kubectl >/dev/null 2>&1; then
  echo "kubectl is not installed." >&2
  exit 1
fi

echo
echo "== current context =="
kubectl config current-context

echo
echo "== nodes =="
kubectl get nodes -o wide

echo
echo "== namespaces =="
kubectl get namespaces

echo
echo "== system pods =="
kubectl get pods -n kube-system -o wide

echo
echo "== storage classes =="
kubectl get storageclass || true

echo
echo "== service accounts =="
kubectl get serviceaccount -A

echo
echo "== RBAC sample =="
kubectl get role,rolebinding -A | head -n 40

echo
echo "== CRDs matching Kubeflow-related names =="
kubectl get crd 2>/dev/null | grep -E 'kubeflow|kserve|katib|notebook|pipeline|trainer|spark' || echo "No Kubeflow-related CRDs found yet."

echo
echo "== ingress and gateway resources =="
kubectl get ingress -A || true
kubectl get gateway -A 2>/dev/null || echo "Gateway API resources are not installed or no Gateway exists."

echo
echo "== GPU resource hint =="
kubectl describe nodes | grep -E 'nvidia.com/gpu|Capacity|Allocatable' -A5 || echo "No nvidia.com/gpu resource found."
