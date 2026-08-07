# Application read-only policy for Vault
path "secret/data/blueprint-app/*" {
  capabilities = ["read", "list"]
}

path "secret/metadata/blueprint-app/*" {
  capabilities = ["read", "list"]
}

# Allow reading database credentials
path "database/creds/blueprint-app" {
  capabilities = ["read", "list"]
}

# Allow reading AWS credentials
path "aws/creds/blueprint-app" {
  capabilities = ["read", "list"]
}