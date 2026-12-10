
## Contenu

| Élément | Rôle |
|---|---|
| `prepare-depot.sh` | Génère le dépôt de départ `depot/` (branches `main` et `vuln-dep`). Docker, git et réseau requis. |
| `app/` | Modèle copié dans `depot/` par le script : `main.go`, `update-dep.sh`, `.dockerignore`, `.gitignore`. On n'y touche pas. |
| `kind-preload.sh` | Préchargement des images Kyverno dans Kind (partie B). |

## Où placer les fichiers

```
depot-init/                  <- votre depot initial
  app/                        <- modèle (ne pas toucher)
  corrige/                    <- solutions, à ne pas distribuer
  prepare-depot.sh
  depot/                    <- GENERE par le script : c'est le depot de travail
    main.go  go.mod  go.sum
    .dockerignore  .gitignore  .trivyignore  update-dep.sh
    Dockerfile.insecure       <- a creer ici (racine de depot/)
    Dockerfile.hardened       <- a creer ici
    gate-build.sh             <- a creer ici
    gate-promotion.sh         <- a creer ici
```

Règle simple : tout se passe à la racine de `depot/` (le dossier qui contient `main.go`). C'est le
contexte de build Docker, et c'est là que les gates lisent `.trivyignore` et les SBOM.

```bash
cd depot-init/depot
cp ../corrige/Dockerfile.* ../corrige/gate-*.sh .   # vous : copie du corrige
docker build -f Dockerfile.insecure -t myapp:baseline .
```


## Préparation (une fois)

1. `./prepare-depot.sh` (par défaut `GO_VERSION=1.27.4` : vérifiez que le tag `golang:<version>` existe et
   que la version est maintenue ; sinon `GO_VERSION=<version> ./prepare-depot.sh`).
