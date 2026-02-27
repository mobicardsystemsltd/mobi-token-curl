#!/bin/bash

# Configuration
MOBICARD_VERSION="2.0"
MOBICARD_MODE="LIVE"
MOBICARD_MERCHANT_ID="4"
MOBICARD_API_KEY="YmJkOGY0OTZhMTU2ZjVjYTIyYzFhZGQyOWRiMmZjMmE2ZWU3NGIxZWM3ZTBiZSJ9"
MOBICARD_SECRET_KEY="NjIwYzEyMDRjNjNjMTdkZTZkMjZhOWNiYjIxNzI2NDQwYzVmNWNiMzRhMzBjYSJ9"
MOBICARD_TOKEN_ID=$(shuf -i 1000000-1000000000 -n 1)
MOBICARD_TXN_REFERENCE=$(shuf -i 1000000-1000000000 -n 1)
MOBICARD_SERVICE_ID="20000"
MOBICARD_SERVICE_TYPE="TOKENIZATION"
MOBICARD_SINGLE_USE_TOKEN_FLAG="0"
MOBICARD_CARD_NUMBER="4242424242424242"
MOBICARD_CARD_EXPIRY_MONTH="02"
MOBICARD_CARD_EXPIRY_YEAR="28"
MOBICARD_CUSTOM_ONE="mobicard_custom_one"
MOBICARD_CUSTOM_TWO="mobicard_custom_two"
MOBICARD_CUSTOM_THREE="mobicard_custom_three"
MOBICARD_EXTRA_DATA="your_custom_data_here_will_be_returned_as_is"

# Create JWT Header
JWT_HEADER=$(echo -n '{"typ":"JWT","alg":"HS256"}' | base64 | tr '+/' '-_' | tr -d '=')

# Create JWT Payload
PAYLOAD_JSON=$(cat << EOF
{
  "mobicard_version": "$MOBICARD_VERSION",
  "mobicard_mode": "$MOBICARD_MODE",
  "mobicard_merchant_id": "$MOBICARD_MERCHANT_ID",
  "mobicard_api_key": "$MOBICARD_API_KEY",
  "mobicard_service_id": "$MOBICARD_SERVICE_ID",
  "mobicard_service_type": "$MOBICARD_SERVICE_TYPE",
  "mobicard_token_id": "$MOBICARD_TOKEN_ID",
  "mobicard_txn_reference": "$MOBICARD_TXN_REFERENCE",
  "mobicard_single_use_token_flag": "$MOBICARD_SINGLE_USE_TOKEN_FLAG",
  "mobicard_card_number": "$MOBICARD_CARD_NUMBER",
  "mobicard_card_expiry_month": "$MOBICARD_CARD_EXPIRY_MONTH",
  "mobicard_card_expiry_year": "$MOBICARD_CARD_EXPIRY_YEAR",
  "mobicard_custom_one": "$MOBICARD_CUSTOM_ONE",
  "mobicard_custom_two": "$MOBICARD_CUSTOM_TWO",
  "mobicard_custom_three": "$MOBICARD_CUSTOM_THREE",
  "mobicard_extra_data": "$MOBICARD_EXTRA_DATA"
}
EOF
)

JWT_PAYLOAD=$(echo -n "$PAYLOAD_JSON" | base64 | tr '+/' '-_' | tr -d '=')

# Generate Signature
HEADER_PAYLOAD="$JWT_HEADER.$JWT_PAYLOAD"
JWT_SIGNATURE=$(echo -n "$HEADER_PAYLOAD" | openssl dgst -sha256 -hmac "$MOBICARD_SECRET_KEY" -binary | base64 | tr '+/' '-_' | tr -d '=')

# Create Final JWT
MOBICARD_AUTH_JWT="$JWT_HEADER.$JWT_PAYLOAD.$JWT_SIGNATURE"

# Make API Call
API_URL="https://mobicardsystems.com/api/v1/card_tokenization"

RESPONSE=$(curl -X POST "$API_URL" \
  -H "Content-Type: application/json" \
  -d "{\"mobicard_auth_jwt\":\"$MOBICARD_AUTH_JWT\"}" \
  --silent)

echo "$RESPONSE" | python -m json.tool
