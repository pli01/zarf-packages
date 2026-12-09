#!/usr/bin/env bash
#
# deploiement de package zarf avec le support de:
#   registry externe (optionnel)
#   utilisation de secrets sops (optionnel)
#
set -euo pipefail

PACKAGE_FILE="${1:?Erreur : Veuillez spécifier le package à déployer. Usage : $0 <chemin-du-package.tar.zst>}"

if [[ ! -f "${PACKAGE_FILE}" ]]; then
  echo "Erreur : Le fichier package ${PACKAGE_FILE} est introuvable." >&2
  exit 1
fi

# 1. Initialisation de Zarf (Avec OU Sans registre externe)
if [[ -n "${REGISTRY_URL:-}" || -n "${REGISTRY_USER:-}" || -n "${REGISTRY_PASSWORD:-}" ]]; then
  # Si au moins une variable est fournie, on exige que les 3 soient définies
  : "${REGISTRY_URL:?Erreur : REGISTRY_URL est manquant (requis.}"
  : "${REGISTRY_USER:?Erreur : REGISTRY_USER est manquant (requis)}"
  : "${REGISTRY_PASSWORD:?Erreur : REGISTRY_PASSWORD est manquant (requis)}"

  zarf init \
    --registry-url "${REGISTRY_URL}" \
    --registry-push-username "${REGISTRY_USER}" \
    --registry-push-password "${REGISTRY_PASSWORD}" \
    --registry-pull-username "${REGISTRY_USER}" \
    --registry-pull-password "${REGISTRY_PASSWORD}" \
    --insecure-skip-tls-verify \
    --confirm
else
  # Aucune variable de registre n'est définie : initialisation standard
  zarf init \
    --insecure-skip-tls-verify \
    --confirm
fi

# 2. Déploiement du package (Avec OU Sans SOPS)
if [[ -n "${SOPS_AGE_KEY:-}" ]]; then
  if [[ ! -f "package-secrets.enc.yaml" ]]; then
    echo "Erreur : SOPS_AGE_KEY est défini mais 'package-secrets.enc.yaml' est introuvable." >&2
    exit 1
  fi

  sops exec-file --no-fifo --filename package-secrets.yaml package-secrets.enc.yaml \
    "zarf package deploy '${PACKAGE_FILE}' \
      --values {} \
      --take-ownership \
      --insecure-skip-tls-verify \
      --confirm"
else
  # SOPS_AGE_KEY n'est pas défini : déploiement sans secrets
  zarf package deploy "${PACKAGE_FILE}" \
    --take-ownership \
    --insecure-skip-tls-verify \
    --confirm
fi
