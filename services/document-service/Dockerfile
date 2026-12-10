# Purpose: container image for the Document Service (presigned URLs).
# Assumption: Python package document_service, listening on 8080.
FROM python:3.12-slim

RUN groupadd --gid 10001 app \
 && useradd --uid 10001 --gid app --shell /usr/sbin/nologin --no-create-home app

WORKDIR /srv
COPY app/ /srv/
USER 10001:10001

EXPOSE 8080
CMD ["python", "-m", "document_service"]
