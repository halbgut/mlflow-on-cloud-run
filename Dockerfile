# syntax=docker/dockerfile:1
FROM python:3.10-slim-bullseye

# Build arguments for non-sensitive configuration only
ARG GCS_BUCKET_URL
ARG ALLOWED_HOSTS

WORKDIR /mlflow

RUN pip install mlflow mlflow[auth]

RUN apt-get update && apt-get install -y wget && rm -rf /var/lib/apt/lists/*

RUN wget https://github.com/benbjohnson/litestream/releases/download/v0.5.3/litestream-0.5.3-linux-x86_64.deb
RUN ls -lah
RUN dpkg -i litestream-0.5.3-linux-x86_64.deb

RUN <<EOF
cat > /etc/litestream.yml <<CONFIG
dbs:
- path: /mlflow/data/mlflow.sqlite3
  replica:
    url: ${GCS_BUCKET_URL}
CONFIG
EOF

ENV MLFLOW_AUTH_CONFIG_PATH=/mlflow/basic_auth.ini

RUN <<EOF
cat > /entrypoint.sh <<ENTRYPOINT
#! /bin/sh

# Generate auth config from environment variables at runtime
cat > /mlflow/basic_auth.ini <<CONFIG
[mlflow]
admin_username=\${ADMIN_USERNAME}
admin_password=\${ADMIN_PASSWORD}
default_permission = READ
database_uri = sqlite:////mlflow/data/mlflow.sqlite3
authorization_function = mlflow.server.auth:authenticate_request_basic_auth
CONFIG

litestream restore -if-replica-exists /mlflow/data/mlflow.sqlite3
litestream replicate &

mlflow server \
  --host 0.0.0.0 \
  --app-name basic-auth \
  --backend-store-uri sqlite:////mlflow/data/mlflow.sqlite3 \
  --allowed-hosts "${ALLOWED_HOSTS}"

ENTRYPOINT
EOF

RUN chmod u+x /entrypoint.sh

EXPOSE 5000
ENTRYPOINT ["/entrypoint.sh"]
