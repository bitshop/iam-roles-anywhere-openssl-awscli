#!/bin/bash
set -e

read -p "Enter CA Name (min 10 chars): " CA_NAME
read -p "Enter CRL Distribution Point (or '--no-crl'): " CRL_DIST_POINT
read -p "Enter AWS Region: " REGION

cat > .env << EOF
CA_NAME="$CA_NAME"
TRUST_ANCHOR_NAME="$CA_NAME"
CRL_DIST_POINT="$CRL_DIST_POINT"
REGION="$REGION"
ROLE_NAME="TEST-rolesanywhere"
PROFILE_NAME="TEST-rolesanywhere-profile"
CERT_DIR="test-cert"
EOF

echo "Configuration saved to .env"
