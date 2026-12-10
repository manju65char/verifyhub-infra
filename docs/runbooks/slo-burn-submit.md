# SLO burn: submit availability
Alerts: SubmitAvailabilityFastBurn (page), SubmitAvailabilitySlowBurn (ticket). Owner: SRE on-call.

## Symptom
API 5xx responses are using the 99.9% error budget faster than allowed.

## First checks
1. Dashboard vh-api-overview: status codes and the 5-minute availability panel.
2. Last Argo CD sync, and the last tag change in platform/values/dev.
3. Scope: one ingress, one pod set, or the whole controller.

## Mitigation
Revert the tag in platform/values/dev through a pull request, and let Argo CD sync. Never edit the cluster by hand.

## After resolution
Open a postmortem with an owner and a due date.
