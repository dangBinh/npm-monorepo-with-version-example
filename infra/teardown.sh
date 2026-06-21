#!/usr/bin/env bash
# Tear down the self-hosted runner stack and deregister the runner.
# Usage: bash infra/teardown.sh
set -euo pipefail

REGION="ap-southeast-1"
STACK="monorepo-runner"

REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner)

echo "Looking up runner ID for $REPO..."
RUNNER_ID=$(gh api "repos/$REPO/actions/runners" \
  --jq '.runners[] | select(.name | startswith("cfn-")) | .id' || true)

if [ -n "$RUNNER_ID" ]; then
  echo "Deregistering runner $RUNNER_ID..."
  gh api -X DELETE "repos/$REPO/actions/runners/$RUNNER_ID" || echo "Warn: deregister failed; continuing."
else
  echo "No matching runner found; continuing."
fi

echo "Deleting stack $STACK..."
aws cloudformation delete-stack --region "$REGION" --stack-name "$STACK"
aws cloudformation wait stack-delete-complete --region "$REGION" --stack-name "$STACK"
echo "Done."
