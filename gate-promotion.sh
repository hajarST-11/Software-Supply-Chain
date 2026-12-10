#!/usr/bin/env bash
set -euo pipefail

STEP="initialisation"
trap 'echo "GATE PROMOTION : ECHEC a l etape : $STEP" >&2' ERR

REF="${1:-}"
SEVERITY="${SEVERITY:-CRITICAL,HIGH}"
IGNOREFILE="${IGNOREFILE:-.trivyignore}"
TRIVY_OPTS=()
if [ "${IGNORE_UNFIXED:-false}" = "true" ]; then
  TRIVY_OPTS+=(--ignore-unfixed)
fi

if [ -z "$REF" ]; then
  echo "Usage: $0 <image@sha256:...>" >&2
  exit 2
fi

case "$REF" in
  *@sha256:*) ;;
  *) echo "ERREUR : reference par digest obligatoire (recu : $REF)" >&2
     exit 2 ;;
esac

if [ -n "${COSIGN_PUBKEY:-}" ]; then
  VERIFY_ARGS=(--key "$COSIGN_PUBKEY")
else
  : "${IDENTITY:?variable IDENTITY manquante}"
  : "${ISSUER:?variable ISSUER manquante}"
  VERIFY_ARGS=(--certificate-identity "$IDENTITY" \
               --certificate-oidc-issuer "$ISSUER")
fi

echo "== 1. Signature et identite =="
STEP="verification de la signature"
cosign verify "${VERIFY_ARGS[@]}" "$REF" > /dev/null

echo "== 2. Attestation SBOM =="
STEP="verification de l attestation SBOM"
cosign verify-attestation --type cyclonedx \
  "${VERIFY_ARGS[@]}" "$REF" > /dev/null

echo "== 3. Nouveau scan de vulnerabilites ($SEVERITY) =="
STEP="nouveau scan de vulnerabilites"
trivy image --exit-code 1 --severity "$SEVERITY" \
  --ignorefile "$IGNOREFILE" \
  ${TRIVY_OPTS[@]+"${TRIVY_OPTS[@]}"} "$REF"

echo "GATE PROMOTION : OK"
