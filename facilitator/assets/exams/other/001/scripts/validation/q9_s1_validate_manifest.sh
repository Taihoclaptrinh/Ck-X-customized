#!/bin/bash
set -euo pipefail
# A registry manifest list does not include the repository tag.
jq -e '
  (.mediaType == "application/vnd.docker.distribution.manifest.list.v2+json" or
   .mediaType == "application/vnd.oci.image.index.v1+json") and
  (.manifests | length > 0 and all(.[];
    (.digest | startswith("sha256:")) and
    (.platform.os | length > 0) and (.platform.architecture | length > 0)))
' /tmp/exam/q9/manifest.json
