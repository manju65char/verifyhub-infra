# Purpose: container image for the Admin Console.
# Assumption: Python package admin_console, listening on 8080.
FROM python:3.12-slim

RUN groupadd --gid 10001 app \
 && useradd --uid 10001 --gid app --shell /usr/sbin/nologin --no-create-home app

WORKDIR /srv
COPY app/ /srv/
USER 10001:10001

EXPOSE 8080
CMD ["python", "-m", "admin_console"]
