# Istio-004: Helm Revisions and Rollback

Review Helm releases, Istio control-plane revisions, namespace revision labels, and Pod recreation. The environment downloads Istio 1.31.0 and 1.32.0, installs the 1.31 control plane with Helm, and needs network access plus enough memory for two control planes during the canary.

Chart paths are under `/tmp/istio-1.31.0/manifests/charts` and `/tmp/istio-1.32.0/manifests/charts`.
