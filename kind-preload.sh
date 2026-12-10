#!/usr/bin/env bash
# Prechage des images Kyverno dans un cluster Kind (evite les telechargements
# simultanes de toute la classe). Liste construite au mieux : verifier ensuite
# qu'aucun pod n'est en ImagePullBackOff.
set -euo pipefail

VERSION="${1:?usage: $0 <version-chart-kyverno> [nom-cluster]}"
CLUSTER="${2:-tp7}"

helm repo add kyverno https://kyverno.github.io/kyverno/ >/dev/null 2>&1 || true
helm repo update >/dev/null

IMAGES="$(helm template kyverno kyverno/kyverno --version "$VERSION" -n kyverno \
  | grep -E '^[[:space:]]*-?[[:space:]]*image:' \
  | sed -E 's/.*image:[[:space:]]*"?([^" ]+)"?.*/\1/' | sort -u)"

echo "$IMAGES"
for i in $IMAGES; do
  docker pull "$i"
  kind load docker-image "$i" --name "$CLUSTER"
done
