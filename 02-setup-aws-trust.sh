#!/bin/bash
set -e

if [ ! -f .env ]; then
    echo "Error: .env file not found. Run 00-setup.sh first."
    exit 1
fi

source .env

CA_CERT_FILE="ca-certificate.pem"

# Check if certificate exists
if [ ! -f "$CA_CERT_FILE" ]; then
    echo "Error: $CA_CERT_FILE not found. Run setup-ca.sh first."
    exit 1
fi

# Create source data JSON file
cat > source.json << EOF
{
  "sourceType": "CERTIFICATE_BUNDLE",
  "sourceData": {
    "x509CertificateData": "$(base64 -w 0 $CA_CERT_FILE)"
  }
}
EOF

# Create trust anchor in IAM Roles Anywhere
echo "Creating trust anchor in IAM Roles Anywhere..."
TRUST_ANCHOR_ARN=$(aws rolesanywhere create-trust-anchor \
    --region "$REGION" \
    --name "$TRUST_ANCHOR_NAME" \
    --source file://source.json \
    --enabled \
    --query 'trustAnchor.trustAnchorArn' \
    --output text)

# Get trust anchor ID from ARN
echo "Get new trust anchor ID..."
TRUST_ANCHOR_ID=$(echo "$TRUST_ANCHOR_ARN" | cut -d'/' -f2)

# Verify it's enabled
echo "Verifying trust anchor status..."
STATUS=$(aws rolesanywhere get-trust-anchor \
    --region "$REGION" \
    --trust-anchor-id "$TRUST_ANCHOR_ID" \
    --query 'trustAnchor.enabled' \
    --output text)

# Clean up temporary file
rm -f source.json

# Append to .env
sed -i "/^TRUST_ANCHOR_ARN=/d" .env
echo "TRUST_ANCHOR_ARN=\"$TRUST_ANCHOR_ARN\"" >> .env

echo "Trust anchor created successfully:"
echo "ARN: $TRUST_ANCHOR_ARN"
echo "Status: $([ "$STATUS" = "True" ] && echo "ENABLED" || echo "DISABLED")"
echo ""
echo "Next steps:"
echo "1. Create IAM role with trust policy for Roles Anywhere"
echo "2. Create profile linking the role to this trust anchor"
echo "3. Issue client certificates from this CA for authentication"
