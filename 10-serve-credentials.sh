#!/bin/bash
set -e

if [ ! -f .env ]; then
    echo "Error: .env file not found. Run 00-setup.sh first."
    exit 1
fi

source .env

aws_signing_helper serve \
  --certificate "$CERT_DIR/client-cert.pem" \
  --private-key "$CERT_DIR/client-key.pem" \
  --trust-anchor-arn $TRUST_ANCHOR_ARN \
  --profile-arn $PROFILE_ARN \
  --role-arn $ROLE_ARN
