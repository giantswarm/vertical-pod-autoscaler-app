{{/* vim: set filetype=mustache: */}}
{{/*
Egress to the cluster DNS, needed only outside kube-system and giantswarm, where the platform allow-dns policy does not apply.
*/}}
{{- define "vertical-pod-autoscaler.ciliumNetworkPolicy.dnsEgress" -}}
{{- if not (has .Release.Namespace (list "kube-system" "giantswarm")) }}
- toEndpoints:
    - matchLabels:
        io.kubernetes.pod.namespace: kube-system
        k8s-app: coredns
    - matchLabels:
        io.kubernetes.pod.namespace: kube-system
        k8s-app: k8s-dns-node-cache
  toPorts:
    - ports:
        - port: "53"
          protocol: ANY
        - port: "1053"
          protocol: ANY
{{- end }}
{{- end -}}

{{/*
Default egress of every component: the kube-apiserver only.
*/}}
{{- define "vertical-pod-autoscaler.ciliumNetworkPolicy.egress" -}}
- toEntities:
    - kube-apiserver
{{- include "vertical-pod-autoscaler.ciliumNetworkPolicy.dnsEgress" . }}
{{- end -}}

{{/*
Metrics ingress from the monitoring agent. Takes a dict with the port.
*/}}
{{- define "vertical-pod-autoscaler.ciliumNetworkPolicy.metricsIngress" -}}
- fromEndpoints:
    - matchLabels:
        io.kubernetes.pod.namespace: kube-system
        app.kubernetes.io/name: alloy
        app.kubernetes.io/instance: alloy-metrics
  toPorts:
    - ports:
        - port: {{ .port | quote }}
          protocol: TCP
{{- end -}}

{{/*
NetworkPolicy fallback: metrics ingress from the monitoring agent.
*/}}
{{- define "vertical-pod-autoscaler.networkPolicy.metricsIngress" -}}
- from:
  - namespaceSelector:
      matchLabels:
        kubernetes.io/metadata.name: kube-system
    podSelector:
      matchLabels:
        app.kubernetes.io/name: alloy
        app.kubernetes.io/instance: alloy-metrics
  ports:
  - protocol: TCP
    port: {{ .port }}
{{- end -}}
