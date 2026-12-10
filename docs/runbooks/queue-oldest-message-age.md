# Oldest job waiting too long
Alert: jobs-oldest-message-age (CloudWatch, page). Owner: SRE on-call.

## Symptom
The oldest message on the jobs queue is older than the threshold, so users are waiting.

## First checks
1. Are Worker pods running? Check KEDA scaling and pod events.
2. Are Workers failing on a dependency (S3, RDS)? Check their logs.
3. Is queue depth rising, or only the age?

## Mitigation
Restore Worker health through Git. If a dependency is down, follow its runbook. Do not purge the queue.
