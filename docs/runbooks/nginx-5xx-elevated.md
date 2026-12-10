# Elevated 5xx on the API
Alert: NginxHigh5xxRate (ticket). Owner: SRE on-call.

## Symptom
More than 5% of API responses have been 5xx for 10 minutes.

## First checks
1. Split by status: 502 (bad upstream), 503 (no ready pods), 504 (upstream timeout).
2. Check pod readiness, and whether a rollout started in the same window.
3. Check database connections and queue age for the same window.

## Mitigation
Revert the tag through Git if a deploy lines up. Scale replicas if CPU is saturated.
