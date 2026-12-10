#!/usr/bin/env bash
# Met a jour une dependance Go dans un conteneur : aucun Go local requis.
# Usage : ./update-dep.sh golang.org/x/net@latest
set -euo pipefail

GO_VERSION="${GO_VERSION:-1.26}"
MOD="${1:?usage: $0 <module>@<version>}"

docker run --rm -u "$(id -u):$(id -g)" \
  -e HOME=/tmp -e GOCACHE=/tmp/gocache -e GOPATH=/tmp/go \
  -v "$PWD":/src -w /src "golang:${GO_VERSION}" \
  sh -c "go get '$MOD' && go mod tidy"

echo "Dependance mise a jour : $MOD (go.mod et go.sum modifies)"
