# Uptime probe failing
Alert: UptimeProbeFailing (page). Owner: SRE on-call.

## Symptom
The in-cluster probe of a public health endpoint has failed for 3 minutes.

## First checks
1. Does nginx show a matching drop in traffic, or only the probe failing?
2. Check WAF logs for blocked requests on /healthz.
3. Check API pod readiness and recent events.

## Mitigation
Revert the tag through Git if pods are not ready. Review any WAF rule before changing it.

## Note
The probe runs inside the cluster. Confirm from outside before declaring recovery.
