/**
 * Question Service
 * Handles question display and navigation
 */

// Process question content to improve formatting and highlighting
function processQuestionContent(content) {
    // First, preserve existing HTML formatting
    let processedContent = content;
    
    // Add highlighting to text in single quotes that isn't already styled
    processedContent = processedContent.replace(
        /`([^`]+)`/g, 
        function(match, text) {
            // Skip if already inside an HTML tag or existing styled element
            if (match.match(/<.*>/) || 
                match.includes('class="code"') || 
                match.includes('class="highlight"')) {
                return match;
            }
            return `<span class="inline-code">${text}</span>`;
        }
    );
    
    // Style inline code with backticks if not already styled
    processedContent = processedContent.replace(
        /`([^`]+)`/g, 
        '<code class="bg-light px-1 rounded">$1</code>'
    );
    
    // Style bold text
    processedContent = processedContent.replace(
        /\*\*([^*]+)\*\*/g, 
        '<strong>$1</strong>'
    );
    
    // Style italic text
    processedContent = processedContent.replace(
        /\*([^*]+)\*/g, 
        '<em>$1</em>'
    );
    
    // Convert literal newline characters to HTML line breaks
    processedContent = processedContent.replace(/\n/g, '<br>');
    
    // Ensure paragraphs have proper spacing and line breaks
    processedContent = processedContent.replace(
        /<\/p><p>/g, 
        '</p>\n<p>'
    );
    
    // Add more spacing between list items
    processedContent = processedContent.replace(
        /<\/li><li>/g, 
        '</li>\n<li>'
    );
    
    return processedContent;
}

// Generate question content HTML
function getStudyLinks(concepts = []) {
    const topics = concepts.map(concept => String(concept).toLowerCase().replace(/[-_]+/g, ' ').replace(/\s+/g, ' ').trim());
    const has = (...patterns) => topics.some(topic => patterns.some(pattern => pattern.test(topic)));
    const links = [];
    const add = (condition, label, url) => { if (condition) links.push({ label, url }); };
    const finish = () => {
        const unique = [...new Map(links.map(link => [link.url, link])).values()];
        return unique.length ? unique.slice(0, 3) : [{ label: 'Kubernetes Documentation', url: 'https://kubernetes.io/docs/' }];
    };

    add(has(/^linux process$/), 'waitpid', 'https://man7.org/linux/man-pages/man2/waitpid.2.html');
    add(has(/^linux fd$/), 'File descriptors', 'https://man7.org/linux/man-pages/man5/proc_pid_fd.5.html');
    add(has(/^linux acl$/), 'Linux ACL', 'https://man7.org/linux/man-pages/man5/acl.5.html');
    add(has(/^linux socket$/), 'TCP', 'https://man7.org/linux/man-pages/man7/tcp.7.html');
    add(has(/^linux resolver$/), 'Name Service Switch', 'https://man7.org/linux/man-pages/man5/nsswitch.conf.5.html');
    add(has(/^linux http$/), 'NGINX proxy_pass', 'https://nginx.org/en/docs/http/ngx_http_proxy_module.html#proxy_pass');
    add(has(/^linux tls$/), 'NGINX HTTPS', 'https://nginx.org/en/docs/http/configuring_https_servers.html');
    add(has(/^linux firewall$/), 'iptables', 'https://man7.org/linux/man-pages/man8/iptables.8.html');
    add(has(/^linux netns$/), 'ip netns', 'https://man7.org/linux/man-pages/man8/ip-netns.8.html');
    add(has(/^linux mtu$/), 'IPv4 PMTU', 'https://www.rfc-editor.org/rfc/rfc1191');
    add(has(/^cgroup v2$/), 'Linux cgroup v2', 'https://docs.kernel.org/admin-guide/cgroup-v2.html');
    add(has(/^systemd$/), 'systemd.unit', 'https://man7.org/linux/man-pages/man5/systemd.unit.5.html');
    add(has(/^fstab$/), 'fstab', 'https://man7.org/linux/man-pages/man5/fstab.5.html');
    add(has(/^ip route$/), 'ip route', 'https://man7.org/linux/man-pages/man8/ip-route.8.html');
    add(has(/^crictl$/), 'crictl', 'https://kubernetes.io/docs/tasks/debug/debug-cluster/crictl/');
    add(has(/^k3s networking$/), 'K3s networking', 'https://docs.k3s.io/networking/networking-services');
    add(has(/^drain$/), 'Drain a node', 'https://kubernetes.io/docs/tasks/administer-cluster/safely-drain-node/');
    add(has(/^etcd recovery$/), 'etcd v3.5 recovery', 'https://etcd.io/docs/v3.5/op-guide/recovery/');
    add(has(/^informer$/), 'Client-go SharedInformer', 'https://pkg.go.dev/k8s.io/client-go/tools/cache#SharedInformer');
    add(has(/^watch$/), 'API Watch', 'https://kubernetes.io/docs/reference/using-api/api-concepts/');
    add(has(/^gc$/), 'Garbage collection', 'https://kubernetes.io/docs/concepts/architecture/garbage-collection/');
    add(has(/^finalizers$/), 'Finalizers', 'https://kubernetes.io/docs/concepts/overview/working-with-objects/finalizers/');
    add(has(/^cri$/), 'CRI', 'https://kubernetes.io/docs/concepts/architecture/cri/');
    add(has(/^cni$/), 'Network plugins', 'https://kubernetes.io/docs/concepts/extend-kubernetes/compute-storage-net/network-plugins/');
    add(has(/^proxy modes$/), 'Service proxy modes', 'https://kubernetes.io/docs/reference/networking/virtual-ips/');
    add(has(/^cilium$/), 'Cilium eBPF', 'https://docs.cilium.io/en/stable/network/kubernetes/kubeproxy-free/');
    add(has(/^pdb$/), 'Disruption budgets', 'https://kubernetes.io/docs/tasks/run-application/configure-pdb/');
    add(has(/^eviction$/), 'Node pressure', 'https://kubernetes.io/docs/concepts/scheduling-eviction/node-pressure-eviction/');
    add(has(/^preemption$/), 'Priority and preemption', 'https://kubernetes.io/docs/concepts/scheduling-eviction/pod-priority-preemption/');
    add(has(/^vpa$/), 'Vertical Pod Autoscaler', 'https://github.com/kubernetes/autoscaler/tree/master/vertical-pod-autoscaler');
    add(has(/^keda$/), 'KEDA Redis Lists', 'https://keda.sh/docs/2.18/scalers/redis-lists/');
    add(has(/^snat$/), 'Service source IP', 'https://kubernetes.io/docs/tutorials/services/source-ip/');
    add(has(/^tls ingress$/), 'Ingress TLS', 'https://kubernetes.io/docs/concepts/services-networking/ingress/#tls');
    add(has(/^csi$/), 'CSI volumes', 'https://kubernetes.io/docs/concepts/storage/volumes/#csi');
    add(has(/^native sidecar$/, /^sidecar pattern$/), 'Native Sidecar Containers', 'https://kubernetes.io/docs/concepts/workloads/pods/sidecar-containers/');
    add(has(/^envoy$/), 'Envoy Static Configuration', 'https://www.envoyproxy.io/docs/envoy/latest/start/quick-start/configuration-static');
    add(has(/^autoscaling$/), 'HPA Walkthrough', 'https://kubernetes.io/docs/tasks/run-application/horizontal-pod-autoscale-walkthrough/');
    add(has(/^anti affinity$/), 'Pod Affinity and Anti-Affinity', 'https://kubernetes.io/docs/concepts/scheduling-eviction/assign-pod-node/');
    add(has(/^authorizationpolicy$/), 'Istio HTTP Authorization', 'https://istio.io/latest/docs/tasks/security/authorization/authz-http/');
    add(has(/^fluentd$/), 'Fluentd tail', 'https://docs.fluentd.org/input/tail');
    add(has(/^grep filter$/), 'Grep filter', 'https://docs.fluentd.org/filter/grep');
    add(has(/^opentelemetry$/), 'Collector pipelines', 'https://opentelemetry.io/docs/collector/configuration/');
    add(has(/^prometheus$/), 'Prometheus recording rules', 'https://prometheus.io/docs/prometheus/latest/configuration/recording_rules/');
    add(has(/^argo cd$/), 'Argo CD sync', 'https://github.com/argoproj/argo-cd/blob/v3.6.7/docs/user-guide/auto_sync.md');
    add(has(/^app of apps$/), 'App of Apps', 'https://argo-cd.readthedocs.io/en/stable/operator-manual/cluster-bootstrapping/');
    add(has(/^self managed argo cd$/), 'Self-managed Argo CD', 'https://argo-cd.readthedocs.io/en/stable/operator-manual/declarative-setup/#manage-argo-cd-using-argo-cd');
    add(has(/^argo cd tls$/), 'Argo CD TLS', 'https://argo-cd.readthedocs.io/en/stable/operator-manual/tls/');
    add(has(/^keycloak$/), 'Keycloak OIDC', 'https://argo-cd.readthedocs.io/en/stable/operator-manual/user-management/keycloak/');
    add(has(/^argo cd rbac$/), 'Argo CD RBAC', 'https://argo-cd.readthedocs.io/en/stable/operator-manual/rbac/');
    add(has(/^argo cd$/) && has(/^helm$/), 'Argo CD and Helm', 'https://github.com/argoproj/argo-cd/blob/v3.6.7/docs/user-guide/helm.md');
    add(has(/^csi$/), 'CSI snapshots', 'https://kubernetes.io/docs/concepts/storage/volume-snapshots/');
    add(has(/^cert manager$/), 'Certificate lifecycle', 'https://cert-manager.io/docs/usage/certificate/');
    add(has(/^gitops$/), 'Argo CD projects', 'https://argo-cd.readthedocs.io/en/stable/user-guide/projects/');
    add(has(/^forward$/), 'Forward output', 'https://docs.fluentd.org/output/forward');

    if (has(/^docker$/, /^docker compose$/)) {
        add(has(/^images?$/, /^tags?$/, /^image inspection$/, /^image manifests$/, /^layers?$/, /^oci(?: format)?$/), 'Docker Images', 'https://docs.docker.com/get-started/docker-concepts/the-basics/what-is-an-image/');
        add(has(/^containers?$/, /^port mapping$/, /^environment variables?$/, /^exec$/, /^container output$/), 'Docker Containers', 'https://docs.docker.com/get-started/docker-concepts/the-basics/what-is-a-container/');
        add(has(/^volumes?$/, /^data persistence$/), 'Docker Volumes', 'https://docs.docker.com/engine/storage/volumes/');
        add(has(/^networking$/, /^dns$/, /^docker compose$/, /^multi container$/), 'Docker Networking', 'https://docs.docker.com/engine/network/');
        add(has(/^docker compose$/, /^multi container$/), 'Docker Compose Networking', 'https://docs.docker.com/compose/how-tos/networking/');
        add(has(/^multi stage builds?$/, /^optimization$/, /^caching$/, /^dockerfile$/), 'Docker Multi-stage Builds', 'https://docs.docker.com/build/building/multi-stage/');
        add(has(/^healthchecks?$/, /^health checks?$/), 'Dockerfile HEALTHCHECK', 'https://docs.docker.com/reference/dockerfile/');
        add(has(/^resource limits?$/, /^container constraints$/, /^cpu management$/, /^cgroups$/), 'Docker Resource Constraints', 'https://docs.docker.com/engine/containers/resource_constraints/');
        add(has(/^configuration$/, /^systemd$/), 'Docker Daemon Configuration', 'https://docs.docker.com/engine/daemon/');
        add(has(/^logging$/, /^logs?$/), 'Docker Logging', 'https://docs.docker.com/engine/logging/');
        add(has(/^security$/, /^non root user$/, /^content trust$/, /^signing$/), 'Docker Engine Security', 'https://docs.docker.com/engine/security/');
        if (has(/^content trust$/, /^signing$/)) links.unshift({ label: 'Docker Content Trust', url: 'https://docs.docker.com/engine/security/trust/' });
        if (!links.length) links.push({ label: 'Get Started with Docker', url: 'https://docs.docker.com/get-started/' });
        return finish();
    }

    add(has(/^helm schema$/), 'Helm schema', 'https://helm.sh/docs/v3/topics/charts/#schema-files');
    add(has(/^helm dependency$/), 'Helm dependency', 'https://helm.sh/docs/v3/helm/helm_dependency_build/');
    add(has(/^subcharts$/), 'Subcharts', 'https://helm.sh/docs/v3/chart_template_guide/subcharts_and_globals/');
    add(has(/^helm upgrade$/), 'Helm upgrade', 'https://helm.sh/docs/v3/helm/helm_upgrade/');
    add(has(/^helm tests$/), 'Helm tests', 'https://helm.sh/docs/v3/topics/chart_tests/');
    if (has(/^helm$/) && !has(/^istio revisions?$/, /^revision tags?$/, /^canary upgrade$/, /^workload migration$/)) {
        add(has(/^repositories?$/, /^repository management$/, /^chart repositories?$/), 'Helm Chart Repositories', 'https://helm.sh/docs/topics/chart_repository/');
        add(has(/^chart creation$/, /^chart packaging$/, /^charts?$/), 'Helm Charts', 'https://helm.sh/docs/topics/charts/');
        add(has(/^value overrides$/, /^values files?$/), 'Helm Values Files', 'https://helm.sh/docs/chart_template_guide/values_files/');
        add(has(/^verification$/, /^chart installation$/, /^package management$/, /^advanced installation$/, /^release upgrade$/, /^release management$/, /^release inspection$/, /^rollback$/), 'Using Helm', 'https://helm.sh/docs/intro/using_helm/');
        add(has(/^debugging$/, /^troubleshooting$/), 'Helm Template Debugging', 'https://helm.sh/docs/chart_template_guide/debugging/');
        add(has(/^chart search$/), 'Helm Search', 'https://helm.sh/docs/helm/helm_search_repo/');
        if (!links.length) links.push({ label: 'Helm Documentation', url: 'https://helm.sh/docs/' });
        return finish();
    }

    const isIstio = has(/^istio$/, /^virtualservice$/, /^destinationrule$/, /^peerauthentication$/, /^authorizationpolicy$/, /^requestauthentication$/, /^serviceentry$/, /^telemetry api$/, /^envoy access logs?$/, /^envoy route debugging$/, /^mtls$/, /^credentialname$/, /^registry only$/, /^revision tags?$/, /^istio revisions?$/, /^canary upgrade$/, /^workload migration$/, /^timeouts?$/, /^retries$/, /^resilience$/, /^circuit breaking$/, /^outlier detection$/);
    if (isIstio) {
        add(has(/^sidecar injection$/, /^istio revisions?$/, /^revision tags?$/, /^canary upgrade$/, /^workload migration$/), 'Istio Sidecar Injection and Revisions', has(/^istio revisions?$/, /^revision tags?$/, /^canary upgrade$/, /^workload migration$/) ? 'https://istio.io/latest/docs/setup/upgrade/canary/' : 'https://istio.io/latest/docs/setup/additional-setup/sidecar-injection/');
        add(has(/^virtualservice$/, /^destinationrule$/, /^subsets?$/, /^weighted routing$/, /^canary release$/, /^header matching$/, /^timeouts?$/, /^retries$/, /^resilience$/, /^circuit breaking$/, /^outlier detection$/, /^egress$/, /^egress control$/, /^egress gateway$/, /^serviceentry$/, /^sidecar$/, /^registry only$/, /^gateway$/, /^ingress gateway$/, /^envoy route debugging$/), 'Istio Traffic Management', 'https://istio.io/latest/docs/concepts/traffic-management/');
        add(has(/^mtls$/, /^authorizationpolicy$/, /^peerauthentication$/, /^requestauthentication$/, /^jwt$/, /^workload identity$/, /^least privilege$/, /^tls termination$/, /^credentialname$/), 'Istio Security', 'https://istio.io/latest/docs/concepts/security/');
        add(has(/^telemetry api$/, /^envoy access logs?$/, /^observability$/), 'Istio Telemetry', 'https://istio.io/latest/docs/tasks/observability/telemetry/');
        add(has(/^helm$/), 'Upgrade Istio with Helm', 'https://istio.io/latest/docs/setup/upgrade/helm/');
        if (!links.length) links.push({ label: 'Istio Documentation', url: 'https://istio.io/latest/docs/' });
        return finish();
    }

    add(has(/^storage classes?$/, /^storage class$/, /^provisioners?$/, /^volume binding$/), 'StorageClasses', 'https://kubernetes.io/docs/concepts/storage/storage-classes/');
    add(has(/^storage$/, /^persistent volumes?$/, /^persistent volume claims?$/, /^pvc$/, /^access modes?$/, /^volume binding$/), 'Persistent Volumes and PVCs', 'https://kubernetes.io/docs/concepts/storage/persistent-volumes/');
    add(has(/^volumes?$/, /^hostpath(?: volumes?)?$/, /^emptydir$/, /^volume mounts?$/, /^shared volumes?$/), 'Kubernetes Volumes', 'https://kubernetes.io/docs/concepts/storage/volumes/');
    add(has(/^binary verification$/), 'Verify Signed Kubernetes Artifacts', 'https://kubernetes.io/docs/tasks/administer-cluster/verify-signed-artifacts/');
    add(has(/^pod security standards?$/, /^pod security policy$/, /^pod security$/), 'Pod Security Standards', 'https://kubernetes.io/docs/concepts/security/pod-security-standards/');
    add(has(/^security context$/, /^capabilities$/, /^seccomp$/, /^read only filesystem$/, /^container hardening$/, /^container security$/, /^non root user$/, /^user context$/), 'Security Contexts', 'https://kubernetes.io/docs/tasks/configure-pod-container/security-context/');
    add(has(/^rbac$/, /^roles?$/, /^role bindings?$/, /^cluster role$/, /^cluster role binding$/, /^least privilege$/), 'RBAC Authorization', 'https://kubernetes.io/docs/reference/access-authn-authz/rbac/');
    add(has(/^service accounts?$/, /^automounting$/, /^workload identity$/), 'Service Accounts', 'https://kubernetes.io/docs/concepts/security/service-accounts/');
    add(has(/^network ?policies?$/, /^network ?policy$/, /^network security$/, /^pod networking$/), 'Network Policies', 'https://kubernetes.io/docs/concepts/services-networking/network-policies/');
    add(has(/^ingress$/, /^ingress rules?$/, /^tls termination$/, /^https$/) && !has(/^network ?policies?$/, /^network ?policy$/), 'Ingress', 'https://kubernetes.io/docs/concepts/services-networking/ingress/');
    add(has(/^gateway api$/, /^httproute$/, /^referencegrant$/, /^cross namespace routing$/), 'Gateway API', 'https://gateway-api.sigs.k8s.io/guides/');
    add(has(/^dns$/, /^coredns$/, /^pod dns policy$/, /^service discovery$/), 'DNS for Services and Pods', 'https://kubernetes.io/docs/concepts/services-networking/dns-pod-service/');
    add(has(/^pod distribution$/), 'Pod Topology Spread Constraints', 'https://kubernetes.io/docs/concepts/scheduling-eviction/topology-spread-constraints/');
    add(has(/^services?$/, /^clusterip$/, /^nodeport$/, /^loadbalancer$/, /^headless services?$/, /^endpoints?$/, /^exposing apps$/), 'Services', 'https://kubernetes.io/docs/concepts/services-networking/service/');
    add(has(/^pods?$/, /^multi container pods?$/, /^multi container$/, /^init containers?$/, /^pod configuration$/, /^pod lifecycle$/, /^sidecar pattern$/, /^workloads?$/) && !has(/^pod distribution$/), 'Pods', 'https://kubernetes.io/docs/concepts/workloads/pods/');
    add(has(/^labels$/, /^selectors?$/, /^node labels?$/, /^node selectors?$/, /^namespace labels$/), 'Labels and Selectors', 'https://kubernetes.io/docs/concepts/overview/working-with-objects/labels/');
    add(has(/^namespaces?$/, /^namespace labels$/), 'Namespaces', 'https://kubernetes.io/docs/concepts/overview/working-with-objects/namespaces/');
    add(has(/^deployments?$/, /^rolling updates?$/, /^rollout restart$/, /^rollback$/, /^replicas$/, /^statefulsets?$/, /^daemonsets?$/, /^deployment configuration$/, /^replicasets?$/), 'Workload Controllers', 'https://kubernetes.io/docs/concepts/workloads/controllers/');
    add(has(/^jobs?$/, /^cronjobs?$/, /^batch processing$/, /^backoff limit$/, /^concurrency policy$/), 'Jobs', 'https://kubernetes.io/docs/concepts/workloads/controllers/job/');
    add(has(/^autoscaling$/, /^scaling$/), 'Horizontal Pod Autoscaling', 'https://kubernetes.io/docs/concepts/workloads/autoscaling/horizontal-pod-autoscale/');
    add(has(/^probes$/, /^liveness$/, /^readiness$/, /^startup probes?$/, /^liveness probes?$/, /^readiness probes?$/, /^health checks?$/), 'Liveness, Readiness, and Startup Probes', 'https://kubernetes.io/docs/concepts/configuration/liveness-readiness-startup-probes/');
    add(has(/^configmaps?$/), 'ConfigMaps and Pod Configuration', 'https://kubernetes.io/docs/concepts/configuration/configmap/');
    add(has(/^environment variables?$/), 'Environment Variables in a Container', 'https://kubernetes.io/docs/tasks/inject-data-application/define-environment-variable-container/');
    add(has(/^secrets?$/, /^tls$/), 'Secrets', 'https://kubernetes.io/docs/concepts/configuration/secret/');
    add(has(/^resource management$/, /^resource limits?$/, /^resource requests?$/, /^cpu management$/, /^memory$/), 'Resource Management', 'https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/');
    add(has(/^limit range$/), 'Limit Ranges', 'https://kubernetes.io/docs/concepts/policy/limit-range/');
    add(has(/^resource quota$/, /^resourcequota$/), 'Resource Quotas', 'https://kubernetes.io/docs/concepts/policy/resource-quotas/');
    add(has(/^scheduling$/, /^node affinity$/, /^anti affinity$/, /^taints?$/, /^tolerations?$/, /^priority$/), 'Scheduling and Eviction', 'https://kubernetes.io/docs/concepts/scheduling-eviction/');
    add(has(/^node maintenance$/, /^cordon$/, /^drain$/, /^uncordon$/), 'Safely Drain a Node', 'https://kubernetes.io/docs/tasks/administer-cluster/safely-drain-node/');
    add(has(/^kubeconfig$/, /^contexts?$/), 'Organizing Cluster Access Using kubeconfig', 'https://kubernetes.io/docs/concepts/configuration/organize-cluster-access-kubeconfig/');
    add(has(/^custom resource definitions?$/, /^custom resources?$/, /^api extensions?$/, /^api groups?$/, /^crds?$/), 'Extending the Kubernetes API', 'https://kubernetes.io/docs/concepts/extend-kubernetes/api-extension/');
    add(has(/^static pods?$/, /^node configuration$/, /^kubelet$/, /^systemd$/), 'Static Pods and Node Configuration', 'https://kubernetes.io/docs/tasks/configure-pod-container/static-pod/');
    add(has(/^mapping$/), 'Mapping', 'https://www.elastic.co/guide/en/elasticsearch/reference/8.17/mapping.html');
    add(has(/^index api$/), 'Index API', 'https://www.elastic.co/guide/en/elasticsearch/reference/8.17/docs-index_.html');
    add(has(/^query dsl$/), 'Query DSL', 'https://www.elastic.co/guide/en/elasticsearch/reference/8.17/query-dsl.html');
    add(has(/^aggregations$/), 'Aggregations', 'https://www.elastic.co/guide/en/elasticsearch/reference/8.17/search-aggregations.html');
    add(has(/^ilm$/), 'ILM', 'https://www.elastic.co/guide/en/elasticsearch/reference/8.17/index-lifecycle-management.html');
    add(has(/^index template$/), 'Index template', 'https://www.elastic.co/guide/en/elasticsearch/reference/8.17/index-templates.html');
    add(has(/^rollover$/), 'Rollover', 'https://www.elastic.co/guide/en/elasticsearch/reference/8.17/indices-rollover-index.html');
    add(has(/^bulk api$/), 'Bulk API', 'https://www.elastic.co/guide/en/elasticsearch/reference/8.17/docs-bulk.html');
    add(has(/^data views$/), 'Data views', 'https://www.elastic.co/guide/en/kibana/8.17/data-views-api-create.html');
    add(has(/^kql$/), 'KQL', 'https://www.elastic.co/guide/en/kibana/8.17/kuery-query.html');
    add(has(/^saved objects$/), 'Saved objects', 'https://www.elastic.co/guide/en/kibana/8.17/saved-objects-api-create.html');
    add(has(/^dashboard$/), 'Dashboard', 'https://www.elastic.co/guide/en/kibana/8.17/dashboard.html');
    add(has(/^filebeat$/), 'Filebeat', 'https://www.elastic.co/guide/en/beats/filebeat/8.17/running-on-kubernetes.html');
    add(has(/^decode json$/), 'Decode JSON', 'https://www.elastic.co/guide/en/beats/filebeat/8.17/decode-json-fields.html');
    add(has(/^grok$/), 'Grok', 'https://www.elastic.co/guide/en/logstash/8.17/plugins-filters-grok.html');
    add(has(/^logstash json$/), 'Logstash JSON', 'https://www.elastic.co/guide/en/logstash/8.17/plugins-filters-json.html');
    add(has(/^logstash conditions$/), 'Logstash conditions', 'https://www.elastic.co/guide/en/logstash/8.17/event-dependent-configuration.html');
    add(has(/^kustomize$/, /^configuration management$/), 'Kustomize', 'https://kubernetes.io/docs/tasks/manage-kubernetes-objects/kustomization/');
    add(has(/^kubectl$/, /^custom columns$/, /^jsonpath$/, /^output formatting$/), 'kubectl and JSONPath', 'https://kubernetes.io/docs/reference/kubectl/');
    add(has(/^lifecycle hooks$/, /^post start$/, /^pre stop$/, /^termination$/), 'Container Lifecycle Hooks', 'https://kubernetes.io/docs/concepts/containers/container-lifecycle-hooks/');
    add(has(/^monitoring$/, /^observability$/), 'Resource Metrics Pipeline', 'https://kubernetes.io/docs/tasks/debug/debug-cluster/resource-metrics-pipeline/');
    add(has(/^logging$/, /^logs$/, /^container output$/), 'Kubernetes Logging', 'https://kubernetes.io/docs/concepts/cluster-administration/logging/');
    add(has(/^troubleshooting$/, /^debugging$/, /^exec$/), 'Debugging Kubernetes Applications', 'https://kubernetes.io/docs/tasks/debug/');

    return finish();
}

function knowledgePanel(lesson, escapeHtml) {
    if (!lesson) return '';
    const sources = lesson.sources
        .filter(source => source.url.startsWith('https://'))
        .map(source => `<li><a href="${escapeHtml(source.url)}" target="_blank" rel="noopener noreferrer">${escapeHtml(source.label)}</a></li>`)
        .join('');
    return `
        <details class="question-knowledge">
            <summary>Kiến thức nền và tài liệu chính thức</summary>
            <h6>${escapeHtml(lesson.title)}</h6>
            <p>${escapeHtml(lesson.mechanism)}</p>
            <p><strong>Ví dụ</strong> · ${escapeHtml(lesson.example)}</p>
            <p><strong>Khi điều tra</strong> · ${escapeHtml(lesson.diagnosis)}</p>
            <strong>Đọc sâu hơn</strong>
            <ul class="mb-0">${sources}</ul>
        </details>`;
}

function investigationGuide(guide, escapeHtml) {
    const steps = guide.steps.map(step => `
        <li>
            <strong>${escapeHtml(step.title)}</strong>
            <button type="button" class="inline-code" title="Sao chép lệnh">${escapeHtml(step.command)}</button>
            ${escapeHtml(step.observe)}
        </li>`).join('');
    return `
        <details class="investigation">
            <summary>Điều tra từng bước</summary>
            <ol>${steps}</ol>
        </details>
        <p class="mt-3 mb-1"><strong>Tự giải thích trước khi Verify</strong></p>
        <p>${escapeHtml(guide.predict)}</p>`;
}

function generateQuestionContent(question) {
    try {
        // Get original data
        const originalData = question.originalData || {};
        const escapeHtml = value => String(value ?? '').replace(/[&<>"']/g, character => ({
            '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'
        })[character]);
        const machineHostname = originalData.machineHostname || 'N/A';
        const namespace = originalData.namespace || 'N/A';
        const concepts = originalData.concepts || [];
        const conceptsString = concepts.join(', ');
        const learningFlow = originalData.learningFlow;
        const guide = originalData.investigation;
        const criteria = (originalData.verification || []).map(check =>
            `<li>${escapeHtml(check.description)} (${escapeHtml(check.weightage)} điểm)</li>`
        ).join('');
        const learningSteps = (learningFlow?.flow || []).map(step => `<li>${escapeHtml(step)}</li>`).join('');
        const lesson = guide && originalData.knowledge;
        const studyLinks = (lesson ? [] : getStudyLinks(concepts)).map(({ label, url }) =>
            `<li><a href="${url}" target="_blank" rel="noopener noreferrer">${label}</a></li>`
        ).join('');
        
        // Format question content with improved styling
        const formattedQuestionContent = processQuestionContent(question.content);
        
        // Create formatted content with minimal layout
        return `
            <div class="d-flex flex-column ${guide ? 'guided-question' : ''}" style="min-height: 100%;">
                <div class="question-header">
                    ${guide ? `
                    <div class="guided-context">
                        <span class="inline-code">ssh ${escapeHtml(machineHostname)}</span>
                        <span>${escapeHtml(guide.mode)}</span>
                        <span id="questionVerifyStatus" class="badge text-bg-secondary">Not verified</span>
                    </div>
                    <div class="guided-path">${escapeHtml(guide.path)}</div>
                    <details class="small">
                        <summary>${lesson ? 'Lộ trình lab' : 'Lộ trình lab và tài liệu'}</summary>
                        <p class="mt-2">${escapeHtml(learningFlow?.problem)}</p>
                        <ol>${learningSteps}</ol>
                        <p>${escapeHtml(learningFlow?.takeaway)}</p>
                        <p class="text-secondary">${escapeHtml(conceptsString)}</p>
                        ${studyLinks ? `<ul>${studyLinks}</ul>` : ''}
                    </details>` : `
                    <div class="mb-3">
                        <strong>Solve this question on instance:</strong> <span class="inline-code">ssh ${machineHostname}</span>
                    </div>
                    
                    <div class="mb-3">
                        <strong>Namespace:</strong> <span class="text-primary">${namespace}</span>
                    </div>
                    
                    <div class="mb-3">
                        <strong>Concepts:</strong> <span class="text-primary">${conceptsString}</span>
                    </div>

                    <div class="mb-3">
                        <strong>Status:</strong> <span id="questionVerifyStatus" class="badge text-bg-secondary">Not verified</span>
                    </div>

                    <div class="mb-3">
                        <strong>Read before solving:</strong>
                        <ul class="mb-0">${studyLinks}</ul>
                    </div>

                    ${learningFlow ? `
                    <details class="mb-3">
                        <summary><strong>Learning flow: ${escapeHtml(learningFlow.title)}</strong></summary>
                        <div class="mt-2">
                            <p><strong>Problem it solves:</strong> ${escapeHtml(learningFlow.problem)}</p>
                            <ol class="mb-2">${learningSteps}</ol>
                            <p class="mb-0"><strong>Key idea:</strong> ${escapeHtml(learningFlow.takeaway)}</p>
                        </div>
                    </details>` : ''}
                    
                    <hr class="my-3">`}
                </div>
                
                <div class="question-body">
                    ${formattedQuestionContent}
                    ${knowledgePanel(lesson, escapeHtml)}
                    ${guide ? investigationGuide(guide, escapeHtml) : ''}
                    ${criteria ? `<details class="mt-3 mb-2">
                        <summary><strong>Verify sẽ kiểm tra những gì?</strong></summary>
                        <ul class="mt-2 mb-0">${criteria}</ul>
                    </details>` : ''}
                </div>
                
                <div id="verifyResult" class="mb-2" aria-live="polite"></div>
                <div class="action-buttons-container mt-auto">
                    <div class="d-flex flex-wrap gap-2 justify-content-between py-2">
                        <button class="btn ${question.flagged ? 'btn-warning' : 'btn-outline-warning'}" id="flagQuestionBtn">
                            <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" fill="currentColor" class="bi bi-flag${question.flagged ? '-fill' : ''} me-2" viewBox="0 0 16 16">
                                <path d="M14.778.085A.5.5 0 0 1 15 .5V8a.5.5 0 0 1-.314.464L14.5 8l.186.464-.003.001-.006.003-.023.009a12.435 12.435 0 0 1-.397.15c-.264.095-.631.223-1.047.35-.816.252-1.879.523-2.71.523-.847 0-1.548-.28-2.158-.525l-.028-.01C7.68 8.71 7.14 8.5 6.5 8.5c-.7 0-1.638.23-2.437.477A19.626 19.626 0 0 0 3 9.342V15.5a.5.5 0 0 1-1 0V.5a.5.5 0 0 1 1 0v.282c.226-.079.496-.17.79-.26C4.606.272 5.67 0 6.5 0c.84 0 1.524.277 2.121.519l.043.018C9.286.788 9.828 1 10.5 1c.7 0 1.638-.23 2.437-.477a19.587 19.587 0 0 0 1.349-.476l.019-.007.004-.002h.001"/>
                            </svg>
                            ${question.flagged ? 'Flagged' : guide ? 'Đánh dấu' : 'Flag for review'}
                        </button>
                        <div class="d-flex gap-2">
                            <button class="btn btn-outline-primary" id="verifyQuestionBtn">Verify</button>
                            <button class="btn btn-success" id="nextQuestionBtn">
                                ${guide ? 'Tiếp' : 'Satisfied with answer'}
                                <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" fill="currentColor" class="bi bi-arrow-right ms-2" viewBox="0 0 16 16">
                                    <path fill-rule="evenodd" d="M1 8a.5.5 0 0 1 .5-.5h11.793l-3.147-3.146a.5.5 0 0 1 .708-.708l4 4a.5.5 0 0 1 0 .708l-4 4a.5.5 0 0 1-.708-.708L13.293 8.5H1.5A.5.5 0 0 1 1 8z"/>
                                </svg>
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        `;
    } catch (error) {
        console.error('Error generating question content:', error);
        return '<div class="alert alert-danger">Error displaying question content. Please try refreshing the page.</div>';
    }
}

// Transform API response to question objects
function transformQuestionsFromApi(data) {
    if (data.questions && Array.isArray(data.questions)) {
        // Transform the questions to match our expected format
        return data.questions.map(q => ({
            id: q.id,
            content: q.question || '', // Map 'question' field to 'content'
            title: `Question ${q.id}`,  // Create a title from the ID
            originalData: q, // Keep original data for reference if needed
            verificationResult: q.verificationResult,
            flagged: false // Add flagged status property
        }));
    }
    return [];
}

// Update question dropdown
function updateQuestionDropdown(questionsArray, dropdownMenu, currentId, onQuestionSelect) {
    // Clear existing dropdown items
    dropdownMenu.innerHTML = '';
    
    // Add items for each question
    questionsArray.forEach((question) => {
        const li = document.createElement('li');
        const a = document.createElement('a');
        a.className = 'dropdown-item';
        a.href = '#';
        a.dataset.question = question.id;
        const label = document.createElement('span');
        label.className = 'd-block fw-semibold';
        label.textContent = `Question ${question.id}`;
        a.appendChild(label);

        const summary = String(question.content || '')
            .split(/\n\s*\n/)
            .map(block => block.replace(/<[^>]*>/g, ' ').replace(/[*#`]/g, '').replace(/\s+/g, ' ').trim())
            .filter(block => block && !/^(Tự kiểm tra|Phỏng vấn)\b/i.test(block))
            .slice(0, 2)
            .join(' · ');
        if (summary) {
            const summaryElement = document.createElement('span');
            summaryElement.className = 'd-block small text-muted text-wrap';
            summaryElement.textContent = summary.length > 180 ? `${summary.slice(0, 177)}…` : summary;
            a.appendChild(summaryElement);
        }
        
        // Add flag icon if question is flagged
        if (question.flagged) {
            const flagIcon = document.createElement('span');
            flagIcon.className = 'flag-icon ms-2';
            flagIcon.innerHTML = '<svg xmlns="http://www.w3.org/2000/svg" width="12" height="12" fill="currentColor" class="bi bi-flag-fill text-warning" viewBox="0 0 16 16"><path d="M14.778.085A.5.5 0 0 1 15 .5V8a.5.5 0 0 1-.314.464L14.5 8l.186.464-.003.001-.006.003-.023.009a12.435 12.435 0 0 1-.397.15c-.264.095-.631.223-1.047.35-.816.252-1.879.523-2.71.523-.847 0-1.548-.28-2.158-.525l-.028-.01C7.68 8.71 7.14 8.5 6.5 8.5c-.7 0-1.638.23-2.437.477A19.626 19.626 0 0 0 3 9.342V15.5a.5.5 0 0 1-1 0V.5a.5.5 0 0 1 1 0v.282c.226-.079.496-.17.79-.26C4.606.272 5.67 0 6.5 0c.84 0 1.524.277 2.121.519l.043.018C9.286.788 9.828 1 10.5 1c.7 0 1.638-.23 2.437-.477a19.587 19.587 0 0 0 1.349-.476l.019-.007.004-.002h.001"/></svg>';
            a.appendChild(flagIcon);
        }

        const checks = question.verificationResult?.verificationResults || [];
        if (checks.length) {
            const verified = checks.every(check => check.validAnswer);
            const statusIcon = document.createElement('span');
            statusIcon.className = `ms-2 fw-bold ${verified ? 'text-success' : 'text-warning'}`;
            statusIcon.textContent = verified ? '✓' : '!';
            statusIcon.setAttribute('aria-label', verified ? 'Verified' : 'Checked, needs work');
            statusIcon.title = verified ? 'Verified' : 'Checked, needs work';
            a.appendChild(statusIcon);
        }
        
        // Add click event
        a.addEventListener('click', function(e) {
            e.preventDefault();
            const clickedQuestionId = this.dataset.question;
            if (onQuestionSelect) {
                onQuestionSelect(clickedQuestionId);
            }
        });
        
        li.appendChild(a);
        dropdownMenu.appendChild(li);
    });
}

export {
    processQuestionContent,
    generateQuestionContent,
    transformQuestionsFromApi,
    updateQuestionDropdown
};
