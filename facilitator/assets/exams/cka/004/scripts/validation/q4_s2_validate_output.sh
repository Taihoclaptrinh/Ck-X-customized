#!/bin/bash
set -e
kubectl logs -n batch-lab job/hello-job | grep -q 'CKA-004'
