#!/bin/bash
source "$(dirname "$0")/../common.sh" || exit 1
checksum() {
  helm template checkout ./web -n shop -f base.yaml -f prod.yaml --set-string banner="$1" -s templates/deploy.yaml |
    k create --dry-run=client -f - -o json | jq -er '.spec.template.metadata.annotations["checksum/config"] | select(test("^[a-f0-9]{64}$"))'
}
a=$(checksum checkout-v1)
b=$(checksum checkout-v2)
test "$a" != "$b"
test "$b" = "$(deploy checkout | jq -er '.spec.template.metadata.annotations["checksum/config"]')"
