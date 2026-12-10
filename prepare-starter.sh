#!/usr/bin/env bash
# Genere le depot de depart du TP7 (reseau et Docker requis).
#   main      : dependance golang.org/x/net a jour
#   vuln-dep  : dependance volontairement ancienne (exercice d'exception)
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
DEST="${1:-$HERE/mon-depot}"
MODULE="${MODULE:-example.com/tp7/myapp}"
export GO_VERSION="${GO_VERSION:-1.27.4}"     # doit correspondre a un tag golang:<version> existant
VULN_VERSION="${VULN_VERSION:-v0.14.0}"     # a valider avec Trivy (voir fin du script)

for c in docker git; do command -v "$c" >/dev/null || { echo "$c introuvable" >&2; exit 1; }; done
[ ! -e "$DEST" ] || { echo "$DEST existe deja" >&2; exit 1; }

gitc() { git -c user.name="TP7" -c user.email="tp7@example.org" "$@"; }
gorun() {
  docker run --rm -u "$(id -u):$(id -g)" \
    -e HOME=/tmp -e GOCACHE=/tmp/gocache -e GOPATH=/tmp/go \
    -v "$PWD":/src -w /src "golang:${GO_VERSION}" "$@"
}

mkdir -p "$DEST"
cp "$HERE"/app/main.go "$HERE"/app/update-dep.sh \
   "$HERE"/app/.dockerignore "$HERE"/app/.gitignore "$DEST/"
chmod +x "$DEST/update-dep.sh"
: > "$DEST/.trivyignore"
cd "$DEST"

gitc init -q -b main
gorun go mod init "$MODULE"
gorun go get golang.org/x/net@latest
gorun go mod tidy
gorun go build ./...
gitc add -A
gitc commit -q -m "Application de depart (dependances a jour)"

gitc switch -q -c vuln-dep
gorun go get "golang.org/x/net@${VULN_VERSION}"
gorun go mod tidy
gorun go build ./...
gitc commit -q -am "Dependance volontairement ancienne (exercice d'exception)"
gitc switch -q main

echo
echo "Depot genere dans : $DEST (branches : main, vuln-dep)"
grep -E '^go |golang.org/x/net' "$DEST/go.mod" || true

if command -v trivy >/dev/null; then
  for b in main vuln-dep; do
    gitc switch -q "$b"
    echo; echo "=== trivy fs sur la branche $b (HIGH,CRITICAL) ==="
    trivy fs -q --scanners vuln --severity HIGH,CRITICAL --exit-code 0 . || true
  done
  gitc switch -q main
else
  echo "trivy absent : verifiez a la main que vuln-dep remonte des HIGH et main aucun."
fi

