#!/bin/bash
set -e

if [ ! -f .env ]; then
    echo "Error: .env file not found. Nothing to clean up."
    exit 1
fi

source .env

echo "Cleaning up AWS resources..."

# Delete Roles Anywhere profile
if [ ! -z "$PROFILE_ARN" ]; then
    PROFILE_ID=$(echo "$PROFILE_ARN" | cut -d'/' -f2)
    echo "Deleting profile: $PROFILE_ARN"
    aws rolesanywhere delete-profile --region "$REGION" --profile-id "$PROFILE_ID" || echo "Profile deletion failed or already deleted"
fi

# Detach policy and delete IAM role
if [ ! -z "$ROLE_NAME" ]; then
    echo "Detaching policy from role: $ROLE_NAME"
    aws iam detach-role-policy --role-name "$ROLE_NAME" --policy-arn "arn:aws:iam::aws:policy/ReadOnlyAccess" || echo "Policy detach failed or already detached"
    
    echo "Deleting IAM role: $ROLE_NAME"
    aws iam delete-role --role-name "$ROLE_NAME" || echo "Role deletion failed or already deleted"
fi

# Delete trust anchor
if [ ! -z "$TRUST_ANCHOR_ARN" ]; then
    TRUST_ANCHOR_ID=$(echo "$TRUST_ANCHOR_ARN" | cut -d'/' -f2)
    echo "Deleting trust anchor: $TRUST_ANCHOR_ARN"
    aws rolesanywhere delete-trust-anchor --region "$REGION" --trust-anchor-id "$TRUST_ANCHOR_ID" || echo "Trust anchor deletion failed or already deleted"
fi

echo "AWS cleanup completed."
