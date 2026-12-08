zarf init --confirm

zarf package deploy zarf-package-platform-gitops-stack-*.tar.zst --confirm

sops exec-file --no-fifo  --filename argocd-values.yaml argocd-secrets.enc.yaml "zarf package deploy zarf-package-platform-gitops-stack-*.tar.zst -v {} --confirm"

