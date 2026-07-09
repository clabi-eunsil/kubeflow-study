#!/usr/bin/env bash
set -euo pipefail

echo "== kubeflow chapter 2: local tool check =="

check_command() {
  local name="$1"
  if command -v "$name" >/dev/null 2>&1; then
    echo "[ok] $name: $(command -v "$name")"
  else
    echo "[missing] $name"
  fi
}

check_command kubectl
check_command kind
check_command minikube
check_command docker
check_command curl

echo
echo "== versions =="

if command -v kubectl >/dev/null 2>&1; then
  # kubectl is the main handle for cluster state. Client version is enough before a cluster exists.
  kubectl version --client=true
  echo
  echo "== kubectl built-in kustomize =="
  kubectl kustomize --help >/dev/null
  echo "[ok] kubectl kustomize is available"
fi

if command -v kind >/dev/null 2>&1; then
  kind version
fi

if command -v minikube >/dev/null 2>&1; then
  minikube version
fi

if command -v docker >/dev/null 2>&1; then
  # kind needs access to a container provider. Docker is the default path in this study.
  docker version --format 'Docker client={{.Client.Version}} server={{.Server.Version}}' || true
fi

echo
echo "Next: bash scripts/02_create_kind_cluster.sh"
