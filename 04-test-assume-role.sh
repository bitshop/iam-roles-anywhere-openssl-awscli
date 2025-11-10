#!/bin/bash
set -e

if [ ! -f .env ]; then
    echo "Error: .env file not found. Run 00-setup.sh first."
    exit 1
fi

source .env

# Check if certificates exist
if [ ! -f "$CERT_DIR/client-cert.pem" ] || [ ! -f "$CERT_DIR/client-key.pem" ]; then
    echo "Error: Client certificates not found. Run setup-roles-and-cert.sh first."
    exit 1
fi

# Check if credential helper exists
if ! command -v aws_signing_helper &> /dev/null; then
    echo "Error: aws_signing_helper not found. Install it first."
    exit 1
fi

echo "Attempting to assume role using client certificate..."
echo "Trust Anchor: $TRUST_ANCHOR_ARN"
echo "Profile: $PROFILE_ARN"
echo "Role: $ROLE_ARN"

# Use AWS signing helper credential process
aws_signing_helper credential-process \
    --certificate "$CERT_DIR/client-cert.pem" \
    --private-key "$CERT_DIR/client-key.pem" \
    --trust-anchor-arn "$TRUST_ANCHOR_ARN" \
    --profile-arn "$PROFILE_ARN" \
    --role-arn "$ROLE_ARN"

echo "Role assumption test completed successfully!"
