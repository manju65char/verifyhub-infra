# Database free storage low
Alert: db-free-storage-low (CloudWatch, page). Owner: SRE on-call.

## Symptom
Free storage on the PostgreSQL instance is below 20 GiB. Writes will fail when it runs out.

## First checks
1. Check growth over the last 7 days in CloudWatch.
2. Check whether storage autoscaling is at its maximum.
3. Check for a large table or a runaway job.

## Mitigation
Raise max allocated storage through a pull request (terraform/envs). Remove data only after a retention review.
