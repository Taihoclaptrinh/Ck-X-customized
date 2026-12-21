# CKA-006: Node Maintenance and DNS

Review `kubectl cordon`, `drain`, and `uncordon`; understand that drain evicts eligible Pods while a Deployment recreates its replicas elsewhere. Know how to inspect and change the current kubeconfig context's namespace. For DNS failures, compare `dnsPolicy` and `dnsConfig`, inspect Pod events, and test a Service's fully qualified cluster DNS name from a Pod.
