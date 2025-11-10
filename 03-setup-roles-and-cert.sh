#!/bin/bash
set -e

if [ ! -f .env ]; then
    echo "Error: .env file not found. Run 00-setup.sh first."
    exit 1
fi

source .env

# Create certificate directory
mkdir -p "$CERT_DIR"

# Get trust anchor ARN
TRUST_ANCHOR_ARN=$(aws rolesanywhere list-trust-anchors \
    --region "$REGION" \
    --query "trustAnchors[?name=='$TRUST_ANCHOR_NAME'].trustAnchorArn" \
    --output text)

if [ -z "$TRUST_ANCHOR_ARN" ]; then
    echo "Error: Trust anchor not found. Run setup-aws-trust.sh first."
    exit 1
fi

# Create trust policy for IAM role
# NOTE: I'm specifying a ROLE_NAME since this is a test setup, you may want this more open in a real setup (with caution and understanding)
cat > trust-policy.json << EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "rolesanywhere.amazonaws.com"
      },
      "Action": [
        "sts:AssumeRole",
        "sts:TagSession",
        "sts:SetSourceIdentity"
        ],
      "Condition": {
        "ArnEquals": {
          "aws:SourceArn": "$TRUST_ANCHOR_ARN"
        },
        "StringEquals": {
          "aws:PrincipalTag/x509Subject/CN": "$ROLE_NAME"
        }
      }
    }
  ]
}
EOF

# Create IAM role
echo "Creating IAM role..."
ROLE_ARN=$(aws iam create-role \
    --role-name "$ROLE_NAME" \
    --assume-role-policy-document file://trust-policy.json \
    --query 'Role.Arn' \
    --output text)

# Attach basic policy (ReadOnlyAccess for testing)
echo "Attaching ReadOnlyAccess policy to role..."
aws iam attach-role-policy \
    --role-name "$ROLE_NAME" \
    --policy-arn "arn:aws:iam::aws:policy/ReadOnlyAccess"

# Create profile
echo "Creating Roles Anywhere profile..."
PROFILE_ARN=$(aws rolesanywhere create-profile \
    --region "$REGION" \
    --name "$PROFILE_NAME" \
    --role-arns "$ROLE_ARN" \
    --query 'profile.profileArn' \
    --enable \
    --output text)

# Generate client certificate
# Create client certificate configuration with required extensions
echo "Generating client certificate..."
cat > client.conf << EOF
[req]
distinguished_name = req_distinguished_name
req_extensions = v3_req
prompt = no

[req_distinguished_name]
CN = $ROLE_NAME

[v3_req]
keyUsage = critical, digitalSignature, keyEncipherment
extendedKeyUsage = clientAuth
subjectKeyIdentifier = hash
EOF

openssl genrsa -out "$CERT_DIR/client-key.pem" 2048

openssl req -new -key "$CERT_DIR/client-key.pem" -out "$CERT_DIR/client.csr" -config client.conf

openssl x509 -req -in "$CERT_DIR/client.csr" -CA ca-certificate.pem -CAkey ca-private-key.pem \
    -CAcreateserial -out "$CERT_DIR/client-cert.pem" -days 1 \
    -extensions v3_req -extfile client.conf

# Clean up
rm -f trust-policy.json client.conf "$CERT_DIR/client.csr"

# Append to .env
sed -i "/^ROLE_ARN=/d" .env
echo "ROLE_ARN=\"$ROLE_ARN\"" >> .env
sed -i "/^PROFILE_ARN=/d" .env
echo "PROFILE_ARN=\"$PROFILE_ARN\"" >> .env

echo "Setup completed successfully:"
echo "Role ARN: $ROLE_ARN"
echo "Profile ARN: $PROFILE_ARN"
echo "Trust Anchor ARN: $TRUST_ANCHOR_ARN"
echo "Client certificate: $CERT_DIR/client-cert.pem"
echo "Client private key: $CERT_DIR/client-key.pem"

echo "NOTE: Your trust policy is very restrictive for testing purposes. Adjust it as needed for your use case."
