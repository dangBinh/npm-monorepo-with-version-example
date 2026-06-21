#!/usr/bin/env bash
# Deploy/Update the self-hosted runner CloudFormation stack.
# Usage: bash infra/deploy.sh
set -euo pipefail

REGION="ap-southeast-1"
STACK="monorepo-runner"
TEMPLATE="$(dirname "$0")/runner.cfn.yaml"

REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner)
echo "Repo: $REPO"

echo "Fetching fresh runner registration token..."
TOKEN=$(gh api -X POST "repos/$REPO/actions/runners/registration-token" --jq .token)

echo "Deploying stack $STACK to $REGION..."
aws cloudformation deploy \
  --region "$REGION" \
  --stack-name "$STACK" \
  --template-file "$TEMPLATE" \
  --capabilities CAPABILITY_IAM \
  --parameter-overrides \
    GitHubRepo="$REPO" \
    RunnerRegistrationToken="$TOKEN"

echo "Stack outputs:"
aws cloudformation describe-stacks \
  --region "$REGION" --stack-name "$STACK" \
  --query 'Stacks[0].Outputs' --output table
