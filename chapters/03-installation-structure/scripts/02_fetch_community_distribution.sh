#!/usr/bin/env bash
set -euo pipefail

REF="${KUBEFLOW_DISTRIBUTION_REF:-v26.03.1}"
DEST_DIR="external/community-distribution/${REF}"
ARCHIVE_URL="https://github.com/kubeflow/community-distribution/archive/refs/heads/${REF}.tar.gz"

echo "== kubeflow chapter 3: fetch community distribution =="
echo "ref: ${REF}"
echo "destination: ${DEST_DIR}"

if [ -d "${DEST_DIR}" ]; then
  echo "[skip] destination already exists: ${DEST_DIR}"
  echo "Remove it first if you want a fresh copy."
  exit 0
fi

if ! command -v curl >/dev/null 2>&1; then
  echo "curl is not installed." >&2
  exit 1
fi

if ! command -v tar >/dev/null 2>&1; then
  echo "tar is not installed." >&2
  exit 1
fi

mkdir -p "external/community-distribution"

tmp_archive="$(mktemp)"
cleanup() {
  rm -f "${tmp_archive}"
}
trap cleanup EXIT

# The official docs currently point at a branch ref. If this fails, check references.md for the latest release path.
curl -L "${ARCHIVE_URL}" -o "${tmp_archive}"

tmp_extract_dir="$(mktemp -d)"
trap 'rm -f "${tmp_archive}"; rm -rf "${tmp_extract_dir}"' EXIT

tar -xzf "${tmp_archive}" -C "${tmp_extract_dir}"
extracted_root="$(find "${tmp_extract_dir}" -maxdepth 1 -mindepth 1 -type d | head -n 1)"
mv "${extracted_root}" "${DEST_DIR}"

echo
echo "Fetched files:"
find "${DEST_DIR}" -maxdepth 2 -type f | sort | head -n 40

echo
echo "Next: bash scripts/03_inspect_manifests.sh"
