# Purpose: container image for the API Gateway.
# Assumption: Python package api_gateway, listening on 8080. Developers confirm the module name and port.
FROM python:3.12-slim

# Fixed non-root user, matching runAsUser in the Helm chart
RUN groupadd --gid 10001 app \
 && useradd --uid 10001 --gid app --shell /usr/sbin/nologin --no-create-home app

WORKDIR /srv
COPY app/ /srv/
USER 10001:10001

EXPOSE 8080
CMD ["python", "-m", "api_gateway"]
