# shellcheck shell=bash
# source floci/env.sh: the AWS tools talk to Floci. The keys mean nothing to the real AWS, which matters because
# version 1 of the AWS CLI ignores the address below for `aws rds`. Use version 2.
export AWS_ENDPOINT_URL=http://localhost:4566 AWS_REGION=us-east-1 AWS_DEFAULT_REGION=us-east-1
if [ -f "$HOME/.config/fraud-detection/aws.env" ]; then
  # shellcheck source=/dev/null
  . "$HOME/.config/fraud-detection/aws.env"
else
  export AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test
fi
export AWS_CONFIG_FILE=/dev/null AWS_SHARED_CREDENTIALS_FILE=/dev/null
export AWS_PAGER=""; unset AWS_PROFILE AWS_SESSION_TOKEN
# The Iceberg library does not read the address above, and would ask the real AWS
export PYICEBERG_CATALOG__FRAUD__S3__ENDPOINT=$AWS_ENDPOINT_URL
