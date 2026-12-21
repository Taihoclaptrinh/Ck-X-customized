#!/bin/bash
set -e
[[ "$(kubectl config view --minify -o jsonpath='{.contexts[0].context.namespace}')" == "context-lab" ]]
