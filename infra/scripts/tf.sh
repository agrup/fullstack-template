#!/usr/bin/env bash
# Thin wrapper around terraform for this repo's two roots.
#
#   scripts/tf.sh global bootstrap            # first run only: create the state bucket with local
#                                             # state, then migrate that state into the bucket
#   scripts/tf.sh global  plan|apply [args]   # uses global/terraform.tfvars
#   scripts/tf.sh services stage plan|apply [args]
#   scripts/tf.sh services production plan|apply [args]
#   scripts/tf.sh <root> [env] <any terraform subcommand> [args]   # e.g. output, state list
#
# Every call runs `terraform init -backend-config=backend.hcl` first (fast when nothing changed)
# and, for services, selects (or creates) the workspace named after the environment.
set -euo pipefail

INFRA_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

usage() {
  sed -n '2,12p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
  exit 1
}

[[ $# -ge 2 ]] || usage
root="$1"
shift

case "$root" in
  global)
    env=""
    var_file="terraform.tfvars"
    ;;
  services)
    env="${1:-}"
    shift || true
    [[ "$env" == "stage" || "$env" == "production" ]] || {
      echo "services needs an environment: stage | production" >&2
      exit 1
    }
    var_file="$env/terraform.tfvars"
    ;;
  *) usage ;;
esac

[[ $# -ge 1 ]] || usage
cmd="$1"
shift

cd "$INFRA_DIR/$root"

[[ -f "$var_file" ]] || {
  echo "Missing $root/$var_file (copy it from $var_file.example)" >&2
  exit 1
}

if [[ "$cmd" == "bootstrap" ]]; then
  [[ "$root" == "global" ]] || { echo "bootstrap is only for global" >&2; exit 1; }
  [[ -f backend.hcl ]] || { echo "Missing global/backend.hcl (copy backend.hcl.example)" >&2; exit 1; }
  override="zz_bootstrap_override.tf"
  trap 'rm -f "$override"' EXIT
  printf 'terraform {\n  backend "local" {}\n}\n' >"$override"
  terraform init -reconfigure
  terraform apply -var-file="$var_file" -target=module.storage "$@"
  rm -f "$override"
  terraform init -migrate-state -force-copy -backend-config=backend.hcl
  rm -f terraform.tfstate terraform.tfstate.backup
  echo "State bucket created and state migrated. Now run: scripts/tf.sh global apply"
  exit 0
fi

[[ -f backend.hcl ]] || {
  echo "Missing $root/backend.hcl (copy it from backend.hcl.example)" >&2
  exit 1
}
terraform init -input=false -backend-config=backend.hcl >/dev/null

if [[ -n "$env" ]]; then
  terraform workspace select -or-create "$env"
fi

case "$cmd" in
  plan | apply | destroy | import | refresh)
    terraform "$cmd" -var-file="$var_file" "$@"
    ;;
  *)
    terraform "$cmd" "$@"
    ;;
esac
