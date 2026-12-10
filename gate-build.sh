#!/usr/bin/env bash
set -euo pipefail

STEP="initialisation"
trap 'echo "GATE BUILD : ECHEC a l etape : $STEP" >&2' ERR

REF="${1:-}"
SEVERITY="${SEVERITY:-CRITICAL,HIGH}"
IGNOREFILE="${IGNOREFILE:-.trivyignore}"
TRIVY_OPTS=()
if [ "${IGNORE_UNFIXED:-false}" = "true" ]; then
  TRIVY_OPTS+=(--ignore-unfixed)
fi
SBOM="${SBOM:-sbom-syft.cdx.json}"

if [ -z "$REF" ]; then
  echo "Usage: $0 <image@sha256:...>" >&2
  exit 2
fi

case "$REF" in
  *@sha256:*) ;;
  *) echo "ERREUR : reference par digest obligatoire (recu : $REF)" >&2
     exit 2 ;;
esac

echo "== 1. Scan de vulnerabilites ($SEVERITY) =="
STEP="scan de vulnerabilites"
trivy image --exit-code 1 --severity "$SEVERITY" \
  --ignorefile "$IGNOREFILE" \
  ${TRIVY_OPTS[@]+"${TRIVY_OPTS[@]}"} "$REF"

echo "== 2. SBOM present et non vide =="
STEP="verification du SBOM ($SBOM)"
jq -e '(.components | length) > 0' "$SBOM" > /dev/null

echo "GATE BUILD : OK"
