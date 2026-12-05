#!/usr/bin/env bash
set -euo pipefail

EXPECTED_REPO="anasgdxj/mobile-agent-testers"
APK_URL="https://github.com/anasgdxj/Mention-the-Muslim-/releases/download/v1.9.0-f9e6bd0/athkar-muslim-1.9.0-f9e6bd0.apk"
APK_NAME="athkar-muslim-1.9.0-f9e6bd0.apk"
TEMPLATE_KEY_SHA256="3852fd09efc2d4fca26e8154e0595b241b82b850ddcc78bbee2961b03fb3a551"

command -v gh >/dev/null 2>&1 || {
  echo "GitHub CLI is missing. In Termux run: pkg install gh"
  exit 1
}
command -v curl >/dev/null 2>&1 || {
  echo "curl is missing. In Termux run: pkg install curl"
  exit 1
}

gh auth status >/dev/null 2>&1 || {
  echo "Authenticate first with: gh auth login"
  exit 1
}

ACTUAL_REPO="$(gh repo view --json nameWithOwner --jq .nameWithOwner)"
if [[ "$ACTUAL_REPO" != "$EXPECTED_REPO" ]]; then
  echo "Run this script from $EXPECTED_REPO. Current repository: $ACTUAL_REPO"
  exit 1
fi

test -s results_public.pem || {
  echo "results_public.pem is missing. Run: bash setup.sh"
  exit 1
}
ACTUAL_KEY_SHA256="$(sha256sum results_public.pem | awk '{print $1}')"
if [[ "$ACTUAL_KEY_SHA256" == "$TEMPLATE_KEY_SHA256" ]]; then
  echo "The template encryption key is still installed."
  echo "Run: bash setup.sh"
  exit 1
fi

SECRET_NAMES="$(gh secret list --json name --jq '.[].name')"
grep -qx ARTIFACT_PASSPHRASE <<<"$SECRET_NAMES" || {
  echo "Missing ARTIFACT_PASSPHRASE. Run: bash setup.sh"
  exit 1
}
if ! grep -qx CLAUDE_CODE_OAUTH_TOKEN <<<"$SECRET_NAMES" &&
   ! grep -qx ANTHROPIC_API_KEY <<<"$SECRET_NAMES" &&
   ! grep -qx LLM_API_KEY <<<"$SECRET_NAMES"; then
  echo "Missing Claude or Anthropic-compatible model secret. Run: bash setup.sh"
  exit 1
fi

BUILD_COMMAND="curl -fL '$APK_URL' -o '$APK_NAME'"

echo "Starting three Android QA personas against اذكر المسلم 1.9.0..."
gh workflow run agent-testers.yml \
  -f android_personas=layla,malik,grace \
  -f ios_personas=none \
  -f app_dir=. \
  -f app_id=com.anasgdxj.athkar \
  -f framework=native \
  -f android_build="$BUILD_COMMAND" \
  -f apk_path="$APK_NAME" \
  -f brief=briefs/athkar-floating-overlay.md \
  -f model=sonnet \
  -f record_video=true \
  -f map=none

sleep 2
RUN_URL="$(gh run list --workflow agent-testers.yml --limit 1 --json url --jq '.[0].url // empty')"
if [[ -n "$RUN_URL" ]]; then
  echo "QA run started: $RUN_URL"
else
  echo "QA run submitted. Open: https://github.com/$EXPECTED_REPO/actions/workflows/agent-testers.yml"
fi
