#!/usr/bin/env bash
# Repoints an existing CloudFront distribution's single origin to a new
# domain, without touching its alias, cert or cache behaviors.
#
# Pass the origin hostname covered by the ALB certificate (origin-<api_domain>),
# not the raw ALB DNS name: CloudFront validates the origin certificate
# against this name and returns 502 when it doesn't match.
#
# Usage: repoint-cloudfront-origin.sh <distribution-id> <new-origin-domain>
#
# Requires: aws cli (cloudfront:GetDistributionConfig + UpdateDistribution)
# and jq. Idempotent — re-running with the same arguments is a no-op update.
set -euo pipefail

DIST_ID="${1:?distribution id required}"
NEW_ORIGIN_DOMAIN="${2:?new origin domain required}"

WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

RAW_CONFIG="$WORKDIR/get-distribution-config.json"
NEW_CONFIG="$WORKDIR/distribution-config.json"

echo "Fetching current config for distribution ${DIST_ID}..."
aws cloudfront get-distribution-config --id "$DIST_ID" > "$RAW_CONFIG"

ETAG=$(jq -r '.ETag' "$RAW_CONFIG")
CURRENT_ORIGIN=$(jq -r '.DistributionConfig.Origins.Items[0].DomainName' "$RAW_CONFIG")

if [ "$CURRENT_ORIGIN" = "$NEW_ORIGIN_DOMAIN" ]; then
  echo "Origin is already ${NEW_ORIGIN_DOMAIN}, nothing to do."
  exit 0
fi

echo "Repointing origin: ${CURRENT_ORIGIN} -> ${NEW_ORIGIN_DOMAIN}"

jq --arg domain "$NEW_ORIGIN_DOMAIN" '.DistributionConfig.Origins.Items[0].DomainName = $domain' "$RAW_CONFIG" \
  | jq '.DistributionConfig' > "$NEW_CONFIG"

aws cloudfront update-distribution \
  --id "$DIST_ID" \
  --if-match "$ETAG" \
  --distribution-config "file://${NEW_CONFIG}"

echo "Done. Edge propagation typically takes a few minutes — check with:"
echo "  aws cloudfront get-distribution --id ${DIST_ID} --query 'Distribution.Status'"
