# Application contract

What the platform assumes about each service. Developers confirm every row, and this file changes first.

| Service | Image | Release | Port | Liveness | Readiness | Environment variables |
|---|---|---|---|---|---|---|
| api-gateway | manjunathachar/api-gateway:0.0.1 | verifyhub-api | 8080 | /healthz | /readyz | QUEUE_URL, DOCUMENT_SERVICE_URL, DB_HOST, DB_NAME, LOG_FORMAT |
| verification-worker | manjunathachar/verification-worker:0.0.1 | verifyhub-worker | none | disabled | disabled | QUEUE_URL, DOCUMENTS_BUCKET, DB_HOST, DB_NAME |
| document-service | manjunathachar/document-service:0.0.1 | verifyhub-document | 8080 | /healthz | /readyz | DOCUMENTS_BUCKET, PRESIGN_TTL_SECONDS, LOG_FORMAT |
| dashboard | manjunathachar/dashboard:0.0.1 | verifyhub-dashboard | 8080 | /healthz | /readyz | API_BASE_URL, LOG_FORMAT |
| admin-console | manjunathachar/admin-console:0.0.1 | verifyhub-admin | 8080 | /healthz | /readyz | API_BASE_URL, LOG_FORMAT |

Metrics used by the alert rules come from ingress-nginx, not from the application:
- nginx_ingress_controller_requests (labels: namespace, ingress, status)
- nginx_ingress_controller_request_duration_seconds_bucket (labels: namespace, ingress, le)

Logging: JSON to stdout, with no personal data in logs.
Image references are assumptions. Images are not built or pushed for this submission.
