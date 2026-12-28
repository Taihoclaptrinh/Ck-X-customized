#!/bin/bash
set -euo pipefail
source /tmp/exam-assets/scripts/validation/common.sh
check_manifest "$target/certificate.json" '
  .spec.issuerRef.kind="Issuer" |
  .spec.dnsNames=["argocd.shop.test"] |
  .spec.secretName="argocd-server-tls"'
