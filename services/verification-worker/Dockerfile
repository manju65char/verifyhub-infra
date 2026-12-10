# Purpose: container image for the Verification Worker.
# Assumption: Python package verification_worker. It has no HTTP port, so EXPOSE is omitted.
FROM python:3.12-slim

RUN groupadd --gid 10001 app \
 && useradd --uid 10001 --gid app --shell /usr/sbin/nologin --no-create-home app

WORKDIR /srv
COPY app/ /srv/
USER 10001:10001

CMD ["python", "-m", "verification_worker"]
