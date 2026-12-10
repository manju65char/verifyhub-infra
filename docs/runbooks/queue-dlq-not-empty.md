# Jobs in the dead-letter queue
Alert: jobs-dlq-not-empty (CloudWatch, page). Owner: SRE on-call.

## Symptom
Messages failed five times and moved to the DLQ. They will not complete on their own.

## First checks
1. Read a sample message and find the failure in the Worker logs.
2. Is it one bad input (poison message), or a systemic failure?

## Mitigation
Fix the cause through a pull request. Then redrive the DLQ messages to the main queue.
Keep the failed messages until the cause is known.
