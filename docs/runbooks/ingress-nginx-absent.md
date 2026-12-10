# ingress-nginx metrics missing
Alert: IngressNginxAbsent (page). Owner: SRE on-call.

## Symptom
Prometheus has no up series for the ingress-nginx controller. Status and latency signals are blind.

## First checks
1. Controller pods in the ingress-nginx namespace.
2. The ServiceMonitor and its label release: kube-prometheus-stack.
3. The Argo CD application ingress-nginx for sync errors.

## Mitigation
Restore through Git. Never edit the cluster by hand.
