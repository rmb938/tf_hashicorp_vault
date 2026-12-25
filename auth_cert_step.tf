resource "vault_auth_backend" "auth_step_cert" {
  path = "step-cert"
  type = "cert"
}

locals {
  # CA bundle for step-cert roles: root first (OpenBao checks that the role's first cert is a CA), then
  # the intermediates. Logins through HAProxy t2 carry only the leaf (`X-SSL-Client-Cert`), and cert
  # auth gets intermediates only from the client's chain, so the role has to trust the intermediate
  # itself. Both files are fetched from step-ca by the workflow on every run, so an intermediate
  # renewal reaches the roles on the next apply.
  step_ca_bundle = join("", [
    "${trimspace(file("/usr/local/share/ca-certificates/smallstep-homelab-prod.crt"))}\n",
    "${trimspace(file("/usr/local/share/ca-certificates/smallstep-homelab-prod-intermediates.crt"))}\n",
  ])
}
