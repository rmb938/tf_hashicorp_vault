# Human admin login for the secrets Terraform doesn't hold (Grafana PDC token, garage secrets, …):
# userpass + TOTP login MFA, read/write on `secret/*`. Nothing secret lives here or in state: the
# real password and the TOTP seed are set by hand in a root session (README).
resource "vault_auth_backend" "userpass" {
  path = "userpass"
  type = "userpass"
}

resource "vault_policy" "admin_secrets_write" {
  name   = "admin-secrets-write"
  policy = <<-EOT
    # KV v1: write hand-made secrets and read them back to check them.
    path "secret/*" {
      capabilities = ["create", "read", "update", "list"]
    }

    # Let the admin change their own password.
    path "auth/userpass/users/rmb938/password" {
      capabilities = ["update"]
    }
  EOT
}

# Creating a userpass user needs a password. This one is random, only exists during the apply
# (ephemeral + write-only, so it's never in state or plan) and nobody knows it; the root session
# replaces it through `auth/userpass/users/rmb938/password`. Keep `password_wo_version` at 1 so
# Terraform never sends a password again.
ephemeral "random_password" "admin_initial" {
  length = 64
}

resource "vault_userpass_auth_backend_user" "admin" {
  mount               = vault_auth_backend.userpass.path
  username            = "rmb938"
  password_wo         = ephemeral.random_password.admin_initial.result
  password_wo_version = 1

  token_policies = [vault_policy.admin_secrets_write.name]
  token_ttl      = 3600
  token_max_ttl  = 3600
  # Main LAN (directly to openbao-N:8200, or through HAProxy: t2 sends X-Forwarded-For and the
  # listener trusts it only from t2) and OPNsense (tailnet SNAT). A single address goes without `/32`:
  # OpenBao reads it back that way, and the provider fails on the mismatch.
  token_bound_cidrs = ["192.168.26.0/24", "192.168.23.254"]
}

resource "vault_identity_entity" "admin" {
  name = "rmb938"
}

resource "vault_identity_entity_alias" "admin_userpass" {
  name           = vault_userpass_auth_backend_user.admin.username
  mount_accessor = vault_auth_backend.userpass.accessor
  canonical_id   = vault_identity_entity.admin.id
}

resource "vault_identity_mfa_totp" "admin" {
  issuer = "openbao-homelab"
  # Default is 5.
  max_validation_attempts = 3
}

resource "vault_identity_mfa_login_enforcement" "admin_userpass" {
  name                  = "userpass-totp"
  mfa_method_ids        = [vault_identity_mfa_totp.admin.method_id]
  auth_method_accessors = [vault_auth_backend.userpass.accessor]
}
