#!/bin/bash
set -euo pipefail
nano_cpus=$(docker inspect --format='{{.HostConfig.NanoCpus}}' limited-resources)
echo "CPU limit in NanoCPUs: $nano_cpus"
[[ "$nano_cpus" =~ ^[0-9]+$ ]] && (( nano_cpus >= 490000000 && nano_cpus <= 510000000 ))
