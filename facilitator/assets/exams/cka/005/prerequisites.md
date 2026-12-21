# CKA-005: Scheduling, RBAC and Networking

Review required node affinity (`nodeSelectorTerms`, `matchExpressions`) and how it differs from a toleration. A toleration permits scheduling onto a tainted node but does not select that node. For RBAC, distinguish a Role's verbs/resources from the RoleBinding that attaches it to a ServiceAccount; `kubectl auth can-i` can test permissions by impersonating that account. For NetworkPolicy, identify the selected Pods, policy direction, peer selector, protocol, and port. NetworkPolicy enforcement depends on the cluster network plugin.
