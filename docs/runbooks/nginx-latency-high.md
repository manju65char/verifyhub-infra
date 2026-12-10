# High p95 latency on the API
Alert: NginxLatencyP95High (ticket). Owner: SRE on-call.

## Symptom
API p95 latency has been above 800 ms for 15 minutes.

## First checks
1. Confirm p95 and p99 on the dashboard, and whether the rise is recent.
2. Compare upstream time with total time. If upstream dominates, the backend is slow.
3. Check database and queue depth for the same window.

## Mitigation
Scale API replicas if CPU is saturated. For a slow database, check connections and long-running queries.
