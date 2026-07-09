#!/usr/bin/env bash
set -euo pipefail

REF="${KUBEFLOW_DISTRIBUTION_REF:-v26.03.1}"
ROOT_DIR="external/community-distribution/${REF}"

echo "== kubeflow chapter 3: inspect manifests =="
echo "root: ${ROOT_DIR}"

if [ ! -d "${ROOT_DIR}" ]; then
  echo "Distribution directory does not exist: ${ROOT_DIR}" >&2
  echo "Run: bash scripts/02_fetch_community_distribution.sh" >&2
  exit 1
fi

echo
echo "== top-level files =="
find "${ROOT_DIR}" -maxdepth 2 -type f | sort | head -n 80

echo
echo "== kustomization files =="
find "${ROOT_DIR}" -name kustomization.yaml -o -name Kustomization | sort

echo
echo "== namespace candidates =="
grep -R "kind: Namespace" "${ROOT_DIR}" --include='*.yaml' --include='*.yml' | head -n 40 || echo "No namespace manifests found."

echo
echo "== CRD candidates =="
grep -R "kind: CustomResourceDefinition" "${ROOT_DIR}" --include='*.yaml' --include='*.yml' | head -n 40 || echo "No CRD manifests found."

echo
echo "== dependency/component path hints =="
find "${ROOT_DIR}" -type f | grep -Ei 'cert-manager|istio|dex|oauth2|pipeline|notebook|katib|trainer|profile|dashboard|registry|kserve|spark' | head -n 120 || true

echo
echo "Tip: choose a kustomization path and render it with:"
echo "kubectl kustomize ${ROOT_DIR}/<path> > /tmp/kubeflow-rendered.yaml"
