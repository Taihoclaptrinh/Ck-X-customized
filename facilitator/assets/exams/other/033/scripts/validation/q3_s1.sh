#!/bin/bash
set -euo pipefail
source /tmp/exam-assets/scripts/validation/common.sh
check_manifest "$target/oidc.json" '
  .issuer="https://sso.shop.test/realms/shop" |
  .clientID="argocd"'
