# Istio-001: Sidecars and Traffic Policies

Review Kubernetes namespaces, Deployments, Services, ServiceAccounts, labels and selectors, and `kubectl rollout restart`. Be comfortable applying YAML and reading container logs.

The lab installs Istio 1.32.0 during environment preparation and needs network access to download Istio and the container images. The cluster is created with one worker. After the environment is ready, make `istioctl` available in the terminal with:

```bash
export PATH="/tmp/istio-1.32.0/bin:$PATH"
```

The three tasks use separate namespaces. Labeling a namespace for injection affects newly created Pods; restart an existing Deployment after changing the label.
