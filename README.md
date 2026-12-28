# tf_hashicorp_vault
Terraform to manage Hashicorp Vault

## Requirements

* Setup JWT auth backend for Github Actions OIDC
  ```bash
  vault auth enable -path=jwt-gha jwt
  vault write auth/jwt-gha/config oidc_discovery_url="https://token.actions.githubusercontent.com" bound_issuer="https://token.actions.githubusercontent.com"
  ```
* Create two roles for this github repo
  * `gha_rmb938_tf_hashicorp_vault` (apply): only the main apply, which runs on a push to `main` in the
    `apply` environment.
  * `gha_rmb938_tf_hashicorp_vault_plan` (plan): PR plans, read-only policy (below).
  ```bash
  vault write auth/jwt-gha/role/gha_rmb938_tf_hashicorp_vault -<<EOF
  {
    "user_claim": "repository",
    "bound_audiences": "https://github.com/rmb938",
    "role_type": "jwt",
    "policies": ["default", "gha_rmb938_tf_hashicorp_vault"],
    "ttl": "1h",
    "bound_claims": {
      "repository_id": ["840079927"],
      "environment": ["apply"],
      "ref": ["refs/heads/main"],
      "ref_type": ["branch"],
      "event_name": ["push"]
    }
  }
  EOF

  vault write auth/jwt-gha/role/gha_rmb938_tf_hashicorp_vault_plan -<<EOF
  {
    "user_claim": "repository",
    "bound_audiences": "https://github.com/rmb938",
    "role_type": "jwt",
    "policies": ["default", "gha_rmb938_tf_hashicorp_vault_plan"],
    "ttl": "1h",
    "bound_claims": {
      "repository_id": ["840079927"],
      "event_name": ["pull_request"]
    }
  }
  EOF
  ```
* Create the apply policy for this github repo TODO: This will forever grow, we need a better way...
  ```bash
  vault policy write gha_rmb938_tf_hashicorp_vault -<<EOF
  path "auth/token/create" {
    capabilities = ["update"]
  }

  path "sys/policies/*" {
    capabilities = ["create", "read", "update", "delete"]
  }

  path "sys/auth/*" {
    capabilities = ["sudo", "create", "read", "update", "delete"]
  }

  path "sys/mounts/*" {
    capabilities = ["create", "read", "update", "delete"]
  }

  path "auth/*" {
    capabilities = ["create", "read", "update", "delete"]
  }

  path "secret/config" {
    capabilities = ["create", "read", "update"]
  }

  path "pki_consul_connect_root/config/issuers" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_consul_connect_root/issuers/generate/root/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_consul_connect_root/issuer/+" {
    capabilities = ["create", "read", "update"]
  }

  path "secret/consul/encrypt_key" {
    capabilities = ["create", "read", "update"]
  }
  path "secret/consul/management_token" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_consul_rpc_root/config/issuers" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_consul_rpc_root/issuers/generate/root/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_consul_rpc_root/issuer/+" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_consul_rpc_root/root/sign-intermediate" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_consul_rpc_intermediate/keys/generate/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_consul_rpc_intermediate/key/+" {
    capabilities = ["create", "read", "update", "delete"]
  }
  path "pki_consul_rpc_intermediate/issuer/+" {
    capabilities = ["read", "update"]
  }
  path "pki_consul_rpc_intermediate/issuers/generate/intermediate/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_consul_rpc_intermediate/issuers/generate/intermediate/existing" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_consul_rpc_intermediate/intermediate/set-signed" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_consul_rpc_intermediate/roles/+" {
    capabilities = ["create", "read", "update", "delete"]
  }
  path "pki_consul_rpc_intermediate/config/issuers" {
    capabilities = ["create", "read", "update", "delete"]
  }

  path "pki_step_x5c_haproxy_root/config/issuers" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_step_x5c_haproxy_root/issuers/generate/root/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_step_x5c_haproxy_root/issuer/+" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_step_x5c_haproxy_root/root/sign-intermediate" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_step_x5c_haproxy_intermediate/keys/generate/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_step_x5c_haproxy_intermediate/key/+" {
    capabilities = ["create", "read", "update", "delete"]
  }
  path "pki_step_x5c_haproxy_intermediate/issuer/+" {
    capabilities = ["read", "update"]
  }
  path "pki_step_x5c_haproxy_intermediate/issuers/generate/intermediate/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_step_x5c_haproxy_intermediate/issuers/generate/intermediate/existing" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_step_x5c_haproxy_intermediate/intermediate/set-signed" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_step_x5c_haproxy_intermediate/config/issuers" {
    capabilities = ["create", "read", "update", "delete"]
  }
  path "pki_step_x5c_haproxy_intermediate/roles/+" {
    capabilities = ["create", "read", "update", "delete"]
  }

  path "consul/config/access" {
    capabilities = ["create", "read", "update"]
  }
  path "consul/roles/gha_*" {
    capabilities = ["create", "read", "update", "delete"]
  }

  path "pki_openstack_postgres_patroni_root/config/issuers" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_postgres_patroni_root/issuers/generate/root/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_postgres_patroni_root/issuer/+" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_postgres_patroni_root/root/sign-intermediate" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_postgres_patroni_intermediate/keys/generate/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_postgres_patroni_intermediate/key/+" {
    capabilities = ["create", "read", "update", "delete"]
  }
  path "pki_openstack_postgres_patroni_intermediate/issuer/+" {
    capabilities = ["read", "update"]
  }
  path "pki_openstack_postgres_patroni_intermediate/issuers/generate/intermediate/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_postgres_patroni_intermediate/issuers/generate/intermediate/existing" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_postgres_patroni_intermediate/intermediate/set-signed" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_postgres_patroni_intermediate/config/issuers" {
    capabilities = ["create", "read", "update", "delete"]
  }
  path "pki_openstack_postgres_patroni_intermediate/roles/+" {
    capabilities = ["create", "read", "update", "delete"]
  }

  path "pki_openstack_postgres_root/config/issuers" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_postgres_root/issuers/generate/root/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_postgres_root/issuer/+" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_postgres_root/root/sign-intermediate" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_postgres_intermediate/keys/generate/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_postgres_intermediate/key/+" {
    capabilities = ["create", "read", "update", "delete"]
  }
  path "pki_openstack_postgres_intermediate/issuer/+" {
    capabilities = ["read", "update"]
  }
  path "pki_openstack_postgres_intermediate/issuers/generate/intermediate/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_postgres_intermediate/issuers/generate/intermediate/existing" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_postgres_intermediate/intermediate/set-signed" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_postgres_intermediate/config/issuers" {
    capabilities = ["create", "read", "update", "delete"]
  }
  path "pki_openstack_postgres_intermediate/roles/+" {
    capabilities = ["create", "read", "update", "delete"]
  }

  path "pki_openstack_rabbitmq_root/config/issuers" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_rabbitmq_root/issuers/generate/root/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_rabbitmq_root/issuer/+" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_rabbitmq_root/root/sign-intermediate" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_rabbitmq_intermediate/keys/generate/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_rabbitmq_intermediate/key/+" {
    capabilities = ["create", "read", "update", "delete"]
  }
  path "pki_openstack_rabbitmq_intermediate/issuer/+" {
    capabilities = ["read", "update"]
  }
  path "pki_openstack_rabbitmq_intermediate/issuers/generate/intermediate/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_rabbitmq_intermediate/issuers/generate/intermediate/existing" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_rabbitmq_intermediate/intermediate/set-signed" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_rabbitmq_intermediate/config/issuers" {
    capabilities = ["create", "read", "update", "delete"]
  }
  path "pki_openstack_rabbitmq_intermediate/roles/+" {
    capabilities = ["create", "read", "update", "delete"]
  }

  path "pki_openstack_rabbitmq_cluster_root/config/issuers" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_rabbitmq_cluster_root/issuers/generate/root/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_rabbitmq_cluster_root/issuer/+" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_rabbitmq_cluster_root/root/sign-intermediate" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_rabbitmq_cluster_intermediate/keys/generate/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_rabbitmq_cluster_intermediate/key/+" {
    capabilities = ["create", "read", "update", "delete"]
  }
  path "pki_openstack_rabbitmq_cluster_intermediate/issuer/+" {
    capabilities = ["read", "update"]
  }
  path "pki_openstack_rabbitmq_cluster_intermediate/issuers/generate/intermediate/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_rabbitmq_cluster_intermediate/issuers/generate/intermediate/existing" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_rabbitmq_cluster_intermediate/intermediate/set-signed" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_rabbitmq_cluster_intermediate/config/issuers" {
    capabilities = ["create", "read", "update", "delete"]
  }
  path "pki_openstack_rabbitmq_cluster_intermediate/roles/+" {
    capabilities = ["create", "read", "update", "delete"]
  }

  path "transit_openstack_keystone_token/keys/+" {
    capabilities = ["create", "read", "update", "delete"]
  }
  path "transit_openstack_keystone_token/keys/+/config" {
    capabilities = ["create", "read", "update", "delete"]
  }

  path "transit_openstack_keystone_receipt/keys/+" {
    capabilities = ["create", "read", "update", "delete"]
  }
  path "transit_openstack_keystone_receipt/keys/+/config" {
    capabilities = ["create", "read", "update", "delete"]
  }
  
  path "transit_openstack_keystone_credential/keys/+" {
    capabilities = ["create", "read", "update", "delete"]
  }
  path "transit_openstack_keystone_credential/keys/+/config" {
    capabilities = ["create", "read", "update", "delete"]
  }

  path "secret/openstack-keystone/expected-service-users/+" {
    capabilities = ["create", "read", "update", "delete"]
  }
  path "secret/openstack-keystone/expected-project-users/+" {
    capabilities = ["create", "read", "update", "delete"]
  }

  path "pki_openstack_ovn_ovsdb_root/config/issuers" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_ovn_ovsdb_root/issuers/generate/root/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_ovn_ovsdb_root/issuer/+" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_ovn_ovsdb_root/root/sign-intermediate" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_ovn_ovsdb_intermediate/keys/generate/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_ovn_ovsdb_intermediate/key/+" {
    capabilities = ["create", "read", "update", "delete"]
  }
  path "pki_openstack_ovn_ovsdb_intermediate/issuer/+" {
    capabilities = ["read", "update"]
  }
  path "pki_openstack_ovn_ovsdb_intermediate/issuers/generate/intermediate/internal" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_ovn_ovsdb_intermediate/issuers/generate/intermediate/existing" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_ovn_ovsdb_intermediate/intermediate/set-signed" {
    capabilities = ["create", "read", "update"]
  }
  path "pki_openstack_ovn_ovsdb_intermediate/config/issuers" {
    capabilities = ["create", "read", "update", "delete"]
  }
  path "pki_openstack_ovn_ovsdb_intermediate/roles/+" {
    capabilities = ["create", "read", "update", "delete"]
  }

  # Admin login (auth_userpass_admin.tf): entity + alias, TOTP method, login enforcement
  path "identity/entity" {
    capabilities = ["create", "update"]
  }
  path "identity/entity/id/*" {
    capabilities = ["create", "read", "update", "delete"]
  }
  path "identity/entity/name/*" {
    capabilities = ["read"]
  }
  path "identity/entity-alias" {
    capabilities = ["create", "update"]
  }
  path "identity/entity-alias/id/*" {
    capabilities = ["create", "read", "update", "delete"]
  }
  path "identity/lookup/entity" {
    capabilities = ["update"]
  }
  path "identity/mfa/method/totp" {
    capabilities = ["create", "update"]
  }
  path "identity/mfa/method/totp/*" {
    capabilities = ["create", "read", "update", "delete"]
  }
  # CI never mints or wipes a TOTP seed; that's done by hand (Admin login, below).
  path "identity/mfa/method/totp/generate" {
    capabilities = ["deny"]
  }
  path "identity/mfa/method/totp/admin-generate" {
    capabilities = ["deny"]
  }
  path "identity/mfa/method/totp/admin-destroy" {
    capabilities = ["deny"]
  }
  path "identity/mfa/login-enforcement/*" {
    capabilities = ["create", "read", "update", "delete"]
  }
  EOF
  ```
* Create the plan policy for this github repo: read-only, covering what `terraform plan` refreshes.
  It can read the secrets this repo manages; they're in its state too, which PR plans can already read.
  Don't widen it to `+/creds/*` (reading those mints credentials) or to `transit_*/export/*`.
  ```bash
  vault policy write gha_rmb938_tf_hashicorp_vault_plan -<<EOF
  path "auth/token/create" {
    capabilities = ["update"]
  }

  # vault_policy
  path "sys/policies/acl/*" {
    capabilities = ["read"]
  }

  # vault_mount, vault_consul_secret_backend
  path "sys/mounts/*" {
    capabilities = ["read"]
  }

  # vault_auth_backend: sys/auth/* is a root path, so reading it needs sudo
  path "sys/auth/step-cert" {
    capabilities = ["read", "sudo"]
  }
  path "sys/auth/userpass" {
    capabilities = ["read", "sudo"]
  }

  # vault_jwt_auth_backend_role, vault_cert_auth_backend_role, vault_userpass_auth_backend_user
  path "auth/jwt-gha/role/*" {
    capabilities = ["read"]
  }
  path "auth/step-cert/certs/*" {
    capabilities = ["read"]
  }
  path "auth/userpass/users/*" {
    capabilities = ["read"]
  }

  # vault_identity_entity, vault_identity_entity_alias, vault_identity_mfa_totp,
  # vault_identity_mfa_login_enforcement (config only; TOTP seeds aren't readable here)
  path "identity/entity/id/*" {
    capabilities = ["read"]
  }
  path "identity/entity-alias/id/*" {
    capabilities = ["read"]
  }
  path "identity/mfa/method/totp/*" {
    capabilities = ["read"]
  }
  path "identity/mfa/login-enforcement/*" {
    capabilities = ["read"]
  }

  # vault_kv_secret
  path "secret/consul/*" {
    capabilities = ["read"]
  }
  path "secret/openstack-keystone/*" {
    capabilities = ["read"]
  }

  # vault_consul_secret_backend (returns address/scheme, not the token), vault_consul_secret_backend_role
  path "consul/config/access" {
    capabilities = ["read"]
  }
  path "consul/roles/*" {
    capabilities = ["read"]
  }

  # pki_*: config_issuers, issuer, key, role
  path "+/config/issuers" {
    capabilities = ["read"]
  }
  path "+/issuer/+" {
    capabilities = ["read"]
  }
  path "+/key/+" {
    capabilities = ["read"]
  }
  path "+/roles/+" {
    capabilities = ["read"]
  }

  # transit_*: vault_transit_secret_backend_key (key metadata, not key material)
  path "+/keys/+" {
    capabilities = ["read"]
  }
  EOF
  ```
* Tailscale trust credentials (admin console → Settings → Trust credentials → OpenID Connect, issuer GitHub),
  no Tailscale secret in GitHub. Both have subject `repo:rmb938/tf_hashicorp_vault:*` and a writable
  `auth_keys` scope:
  * `apply`: claims `repository_id=840079927` + `environment=apply`, tag `tag:githubactions-tf-hashicorp-vault`.
  * `plan`: claim `repository_id=840079927`, tag `tag:githubactions-tf-hashicorp-vault-plan`.

  Their client IDs and audiences go in `main.yaml` / `pr.yaml` (not secret). Both tags need a `tagOwners`
  entry in the tailnet policy.

## Admin login

`auth_userpass_admin.tf` sets up userpass user `rmb938` with TOTP login MFA, for writing the secrets that
aren't in Terraform (KV v1, `secret/*`, write-only). Terraform creates the user with a random password that
no one knows. Set the real password and the TOTP seed once, by hand, in a root session on an OpenBao node
(`BAO_ADDR=unix:///run/openbao/openbao.sock`), after the first apply:

```bash
read -rs P && printf %s "$P" | bao write auth/userpass/users/rmb938/password password=- && unset P
E=$(bao read -field=id identity/entity/name/rmb938)
M=$(bao list -format=json identity/mfa/method/totp | jq -r '.[0]')
bao write -field=url identity/mfa/method/totp/admin-generate method_id="$M" entity_id="$E"
```

Add the `otpauth://` URL to the authenticator app, then clear the terminal. To replace a seed, run
`admin-destroy` (same parameters) first. Log in from the LAN, either directly to a node or through
HAProxy (`token_bound_cidrs`: main LAN + OPNsense):

```bash
BAO_ADDR=https://openbao-1.us-homelab1.hl.rmb938.me:8200 bao login -method=userpass username=rmb938
```
