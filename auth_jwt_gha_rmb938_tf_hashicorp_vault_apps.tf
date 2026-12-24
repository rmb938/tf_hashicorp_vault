resource "vault_policy" "gha_rmb938_tf_hashicorp_vault_apps" {
  name = "gha_rmb938_tf_hashicorp_vault_apps"

  policy = <<EOT
path "${vault_consul_secret_backend.consul.path}/creds/${vault_consul_secret_backend_role.gha_rmb938_tf_hashicorp_vault_apps.name}" {
  capabilities = ["read"]
}

path "auth/token/create" {
  capabilities = ["update"]
}

# App resources only: tf_hashicorp_vault_apps names every policy and role app-<name>, so this
# role can't touch the default policy, other CI roles' policies, or core step-cert/Consul roles.
path "sys/policies/acl/app-*" {
  capabilities = ["create", "read", "update", "delete"]
}

path "sys/policies/acl/default" {
  capabilities = ["deny"]
}

path "auth/${vault_auth_backend.auth_step_cert.path}/certs/app-*" {
  capabilities = ["create", "read", "update", "delete"]
}

path "${vault_consul_secret_backend.consul.path}/roles/app-*" {
  capabilities = ["create", "read", "update", "delete"]
}
EOT
}

resource "vault_jwt_auth_backend_role" "gha_rmb938_tf_hashicorp_vault_apps" {
  backend   = "jwt-gha"
  role_name = "gha_rmb938_tf_hashicorp_vault_apps"

  user_claim      = "repository"
  bound_audiences = ["https://github.com/rmb938"]
  role_type       = "jwt"
  token_policies  = ["default", vault_policy.gha_rmb938_tf_hashicorp_vault_apps.name]
  token_ttl       = "3600" # 1h
  # Only the main apply: a push to main, in the `apply` environment.
  bound_claims = {
    repository_id = "929992146"
    environment   = "apply"
    ref           = "refs/heads/main"
    ref_type      = "branch"
    event_name    = "push"
  }
}

# Main apply's Consul token: short-lived creds instead of the static management token. Not a
# privilege cut (consul_acl_policy needs acl = "write", which can mint any token), but nothing
# long-lived sits in CI's reach and a leaked token expires. Like the plan role below, creating
# this role doesn't contact Consul.
resource "vault_consul_secret_backend_role" "gha_rmb938_tf_hashicorp_vault_apps" {
  backend         = vault_consul_secret_backend.consul.path
  name            = "gha_rmb938_tf_hashicorp_vault_apps"
  consul_policies = ["global-management"]
  ttl             = 3600 # 1h, the lease is revoked with the job's Vault token
  max_ttl         = 3600
}

# PR plans: read-only. Consul access is a short-lived read-only token from
# vault_consul_secret_backend_role.gha_rmb938_tf_hashicorp_vault_apps_plan, not the management token.
resource "vault_policy" "gha_rmb938_tf_hashicorp_vault_apps_plan" {
  name = "gha_rmb938_tf_hashicorp_vault_apps_plan"

  policy = <<EOT
path "auth/token/create" {
  capabilities = ["update"]
}

path "${vault_consul_secret_backend.consul.path}/creds/${vault_consul_secret_backend_role.gha_rmb938_tf_hashicorp_vault_apps_plan.name}" {
  capabilities = ["read"]
}

path "sys/policies/acl/app-*" {
  capabilities = ["read"]
}

path "auth/${vault_auth_backend.auth_step_cert.path}/certs/app-*" {
  capabilities = ["read"]
}

path "${vault_consul_secret_backend.consul.path}/roles/app-*" {
  capabilities = ["read"]
}
EOT
}

resource "vault_jwt_auth_backend_role" "gha_rmb938_tf_hashicorp_vault_apps_plan" {
  backend   = "jwt-gha"
  role_name = "gha_rmb938_tf_hashicorp_vault_apps_plan"

  user_claim      = "repository"
  bound_audiences = ["https://github.com/rmb938"]
  role_type       = "jwt"
  token_policies  = ["default", vault_policy.gha_rmb938_tf_hashicorp_vault_apps_plan.name]
  token_ttl       = "3600" # 1h
  bound_claims = {
    repository_id = "929992146"
    event_name    = "pull_request"
  }
}

# builtin/global-read-only: acl = "read" (needed to refresh consul_acl_policy) plus read on all KV,
# nodes and services; token secrets stay redacted without acl:write. Creating this role doesn't
# contact Consul: the policy name is only resolved when creds are issued.
resource "vault_consul_secret_backend_role" "gha_rmb938_tf_hashicorp_vault_apps_plan" {
  backend         = vault_consul_secret_backend.consul.path
  name            = "gha_rmb938_tf_hashicorp_vault_apps_plan"
  consul_policies = ["builtin/global-read-only"]
  ttl             = 3600 # 1h, the lease is revoked with the job's Vault token
  max_ttl         = 3600
}
