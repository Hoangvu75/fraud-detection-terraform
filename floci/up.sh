#!/usr/bin/env bash
# Creates the platform on Floci. Safe to run again: it starts Floci when it is stopped and
# leaves a resource that already exists.
set -euo pipefail
cd "$(dirname "$0")/.."

step() { printf '\n==> %s\n' "$*"; }

step "Tools"
for tool in docker aws terraform kubectl; do
  command -v "$tool" >/dev/null || { echo "missing: $tool (see README.md)" >&2; exit 1; }
done
[[ $(aws --version) == aws-cli/2* ]] || { echo "version 1 of the AWS CLI sends 'aws rds' to the real AWS: install 2" >&2; exit 1; }

step "Floci"
docker compose -f floci/compose.yaml up -d
for _ in {1..60}; do
  curl -fsS http://localhost:4566/_floci/health >/dev/null && break
  sleep 2
done
curl -fsS http://localhost:4566/_floci/health >/dev/null

step "Operator"
# EKS on Floci refuses the public test key.
operator_env="$HOME/.config/fraud-detection/aws.env"
# shellcheck source=floci/env.sh
source floci/env.sh
# Floci accepts keys it does not know, so asking who we are would not notice a Floci that started empty
known_keys=$(aws iam list-access-keys --user-name operator --output text 2>/dev/null || true)
if [[ "$known_keys" != *"$AWS_ACCESS_KEY_ID"* ]]; then
  export AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test
  aws iam get-user --user-name operator >/dev/null 2>&1 || aws iam create-user --user-name operator >/dev/null
  aws iam attach-user-policy --user-name operator \
    --policy-arn arn:aws:iam::aws:policy/AdministratorAccess
  for key in $(aws iam list-access-keys --user-name operator --query 'AccessKeyMetadata[].AccessKeyId' --output text); do
    aws iam delete-access-key --user-name operator --access-key-id "$key"
  done
  mkdir -p "$(dirname "$operator_env")"
  umask 077
  # The secret is written to the file and never printed
  read -r access_key secret_key < <(
    aws iam create-access-key --user-name operator \
      --query 'AccessKey.[AccessKeyId,SecretAccessKey]' --output text
  )
  printf 'export AWS_ACCESS_KEY_ID=%s\nexport AWS_SECRET_ACCESS_KEY=%s\n' \
    "$access_key" "$secret_key" >"$operator_env"
  chmod 600 "$operator_env"
fi
# shellcheck source=floci/env.sh
source floci/env.sh

step "State bucket"
if ! aws s3api head-bucket --bucket fraud-tfstate >/dev/null 2>&1; then
  aws s3api create-bucket --bucket fraud-tfstate >/dev/null
fi
aws s3api put-bucket-versioning --bucket fraud-tfstate --versioning-configuration Status=Enabled

step "Platform"
terraform -chdir=aws init
terraform -chdir=aws apply "$@"

step "Kubeconfig"
mkdir -p "$HOME/.kube"
aws eks update-kubeconfig --name fraud --kubeconfig "$HOME/.kube/fraud" --alias fraud
user=$(kubectl --kubeconfig "$HOME/.kube/fraud" config view --minify -o jsonpath='{.users[0].name}')
for name in AWS_ENDPOINT_URL AWS_REGION AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_CONFIG_FILE AWS_SHARED_CREDENTIALS_FILE; do
  kubectl --kubeconfig "$HOME/.kube/fraud" config set-credentials "$user" --exec-env "$name=${!name}"
done
chmod 600 "$HOME/.kube/fraud"

step "Addresses"
curl -s http://localhost:4566/_floci/ui >/dev/null # the first visit starts the console
echo "Floci console  http://localhost:4566/_floci/ui"
