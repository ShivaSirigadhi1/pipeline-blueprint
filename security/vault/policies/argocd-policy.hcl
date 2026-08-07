# ArgoCD policy for syncing Kubernetes secrets from Vault
path "secret/data/blueprint-app/*" {
  capabilities = ["read", "list"]
}

path "secret/metadata/blueprint-app/*" {
  capabilities = ["read", "list"]
}

# Allow ArgoCD to read auth config
path "auth/kubernetes/login" {
  capabilities = ["create", "read", "update"]
}

# Allow reading dynamic secrets
path "database/creds/blueprint-app" {
  capabilities = ["read"]
}

path "aws/creds/blueprint-app" {
  capabilities = ["read"]
}