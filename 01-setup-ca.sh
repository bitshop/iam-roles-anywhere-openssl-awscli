#!/bin/bash
set -e

if [ ! -f .env ]; then
    echo "Error: .env file not found. Run 00-setup.sh first."
    exit 1
fi

source .env

# Generate ca.conf file
echo "Generating ca.conf..."
cat > ca.conf << EOF
[ca]
default_ca = CA_default

[CA_default]
dir = .
database = \$dir/index.txt
serial = \$dir/serial
certificate = \$dir/ca-certificate.pem
private_key = \$dir/ca-private-key.pem
default_md = sha256
default_days = 365
default_crl_days = 30
policy = policy_any

[policy_any]
countryName = optional
stateOrProvinceName = optional
localityName = optional
organizationName = optional
organizationalUnitName = optional
commonName = supplied
emailAddress = optional

[req]
distinguished_name = req_distinguished_name
x509_extensions = v3_ca
prompt = no

[req_distinguished_name]
CN = $CA_NAME

[v3_ca]
basicConstraints = critical,CA:true
keyUsage = critical,keyCertSign,cRLSign
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
EOF

# Add CRL distribution point if not --no-crl
if [ "$CRL_DIST_POINT" != "--no-crl" ]; then
    echo "crlDistributionPoints = URI:$CRL_DIST_POINT" >> ca.conf
fi

# Generate ECDSA P-521 private key
echo "Generating CA private key..."
openssl ecparam -genkey -name secp521r1 -out ca-private-key.pem

# Generate self-signed CA certificate (10 years)
echo "Generating CA certificate..."
openssl req -new -x509 -key ca-private-key.pem -out ca-certificate.pem -days 3650 -config ca.conf

# Initialize CA database
echo "Initializing CA database..."
touch index.txt
echo 01 > serial

# Create CRL
echo "Generating CRL..."
openssl ca -config ca.conf -gencrl -out ca.crl

# Set secure permissions
chmod 600 ca-private-key.pem
chmod 644 ca-certificate.pem ca.crl ca.conf

echo "CA setup complete:"
echo "- Configuration: ca.conf"
echo "- Private key: ca-private-key.pem"
echo "- Certificate: ca-certificate.pem"
echo "- CRL: ca.crl"