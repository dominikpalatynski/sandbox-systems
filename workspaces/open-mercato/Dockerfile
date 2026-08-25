FROM node:24-bookworm-slim

ARG PM2_VERSION=7.0.3
ARG CODE_SERVER_VERSION=4.96.4
ARG CODEX_VERSION=latest
ARG CEZ_VERSION=0.9.2
ARG YARN_VERSION=4.12.0
ARG CREATE_MERCATO_APP_VERSION=develop
ARG TARGETARCH

ENV DEBIAN_FRONTEND=noninteractive \
    SANDBOX_ROOT=/opt/sandbox \
    PROJECT_DIR=/workspace/project \
    BIND_ADDR=0.0.0.0:8080 \
    HOST=0.0.0.0 \
    USER_DATA_DIR=/home/sandbox-systems/.local/share/code-server \
    CODEX_HOME=/home/sandbox-systems/.codex \
    XDG_CONFIG_HOME=/home/sandbox-systems/.config \
    PATH=/opt/sandbox/pm2/bin:/opt/sandbox/opencode/bin:${PATH} \
    POSTGRES_HOST=127.0.0.1 \
    POSTGRES_PORT=5432 \
    POSTGRES_USER=postgres \
    POSTGRES_DB=app \
    DATABASE_URL=postgresql://postgres@127.0.0.1:5432/app \
    POSTGRES_LOCAL=true \
    APP_URL=http://localhost:3000 \
    JWT_SECRET=sandbox-open-mercato-dev-secret \
    AUTH_SECRET=sandbox-open-mercato-dev-auth-secret \
    CEZ_VERSION=${CEZ_VERSION} \
    CEZAR_PORT=4321 \
    CEZAR_INTERNAL_PORT=14321

RUN mkdir -p \
        "${PROJECT_DIR}" \
        "${SANDBOX_ROOT}/entrypoint" \
        "${SANDBOX_ROOT}/postgres-init" \
        "${SANDBOX_ROOT}/seed-src-code" \
        "${SANDBOX_ROOT}/cezar" \
        "${SANDBOX_ROOT}/code-server" \
        "${SANDBOX_ROOT}/pm2" \
        "${SANDBOX_ROOT}/opencode/bin" \
        "${SANDBOX_ROOT}/codex" \
        "${SANDBOX_ROOT}/seeds/open-mercato"

# tini is PID 1 in the container. The other packages provide the tools used by
# the workspace entrypoint and by the Open Mercato development process.
RUN apt-get update \
    && apt-get install --no-install-recommends -y \
        bash \
        ca-certificates \
        curl \
        git \
        postgresql \
        postgresql-client \
        tini \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://opencode.ai/install | bash \
    && install -m 0755 /root/.opencode/bin/opencode \
        "${SANDBOX_ROOT}/opencode/bin/opencode" \
    && rm -rf /root/.opencode

RUN npm install --global --unsafe-perm=true --prefix "${SANDBOX_ROOT}/pm2" \
        "pm2@${PM2_VERSION}" \
        "@openai/codex@${CODEX_VERSION}" \
    && corepack enable \
    && COREPACK_HOME="${SANDBOX_ROOT}/corepack" \
       corepack prepare "yarn@${YARN_VERSION}" --activate

ENV COREPACK_HOME=/opt/sandbox/corepack

RUN curl --fail --silent --show-error --location \
        "https://github.com/coder/code-server/releases/download/v${CODE_SERVER_VERSION}/code-server-${CODE_SERVER_VERSION}-linux-${TARGETARCH}.tar.gz" \
        --output /tmp/code-server.tar.gz \
    && tar -xzf /tmp/code-server.tar.gz -C /tmp \
    && cp -a \
        "/tmp/code-server-${CODE_SERVER_VERSION}-linux-${TARGETARCH}/." \
        "${SANDBOX_ROOT}/code-server/" \
    && rm -rf \
        "/tmp/code-server-${CODE_SERVER_VERSION}-linux-${TARGETARCH}" \
    && rm /tmp/code-server.tar.gz

# Generate the Open Mercato workspace in a clean directory and install its
# Yarn 4 dependencies into the immutable seed copied into new sandboxes.
RUN npx --yes "create-mercato-app@${CREATE_MERCATO_APP_VERSION}" \
        "${SANDBOX_ROOT}/seeds/open-mercato" \
        --skip-agentic-setup \
        --no-init-git \
    && cp "${SANDBOX_ROOT}/seeds/open-mercato/.env.example" \
        "${SANDBOX_ROOT}/seeds/open-mercato/.env" \
    && cd "${SANDBOX_ROOT}/seeds/open-mercato" \
    && yarn install \
    && yarn generate

COPY shared/code-server/code-server.sh ${SANDBOX_ROOT}/code-server/code-server.sh
COPY shared/cezar/cezar.js ${SANDBOX_ROOT}/cezar/cezar.js
COPY shared/postgres/postgres-init.sh ${SANDBOX_ROOT}/postgres-init/postgres-init.sh
COPY shared/postgres/postgres-init-db.sh ${SANDBOX_ROOT}/postgres-init/postgres-init-db.sh
COPY shared/postgres/postgres-server ${SANDBOX_ROOT}/postgres-init/postgres-server
COPY shared/postgres/postgres-initdb ${SANDBOX_ROOT}/postgres-init/postgres-initdb
COPY shared/postgres/postgres-pg-ctl ${SANDBOX_ROOT}/postgres-init/postgres-pg-ctl
COPY workspaces/open-mercato/start.sh ${SANDBOX_ROOT}/entrypoint/start.sh
COPY workspaces/open-mercato/seed-src-code.sh ${SANDBOX_ROOT}/seed-src-code/seed-src-code.sh
COPY workspaces/open-mercato/ecosystem.config.cjs ${SANDBOX_ROOT}/ecosystem.config.cjs
COPY shared/codex/config.toml ${SANDBOX_ROOT}/codex/config.toml
COPY shared/opencode/opencode.json ${SANDBOX_ROOT}/opencode/opencode.json

RUN chmod 0755 \
        ${SANDBOX_ROOT}/code-server/code-server.sh \
        ${SANDBOX_ROOT}/cezar/cezar.js \
        ${SANDBOX_ROOT}/postgres-init/postgres-init.sh \
        ${SANDBOX_ROOT}/postgres-init/postgres-init-db.sh \
        ${SANDBOX_ROOT}/postgres-init/postgres-server \
        ${SANDBOX_ROOT}/postgres-init/postgres-initdb \
        ${SANDBOX_ROOT}/postgres-init/postgres-pg-ctl \
        ${SANDBOX_ROOT}/seed-src-code/seed-src-code.sh \
        ${SANDBOX_ROOT}/entrypoint/start.sh \
    && chmod 0644 \
        "${SANDBOX_ROOT}/ecosystem.config.cjs" \
        "${SANDBOX_ROOT}/codex/config.toml" \
        "${SANDBOX_ROOT}/opencode/opencode.json" \
    # node:bookworm-slim already provides UID/GID 1000; reuse it so the image
    # matches the user identity used by the Vercel sandbox.
    && groupmod --new-name sandbox-systems node \
    # The target home may already exist in a runtime-provided base image, so
    # update the account path without asking usermod to move the directory.
    && usermod --login sandbox-systems --home /home/sandbox-systems node \
    && mkdir -p "${USER_DATA_DIR}" "${CODEX_HOME}" "${XDG_CONFIG_HOME}/opencode" \
        /home/sandbox-systems/.local/state/sandbox/postgres \
        /home/sandbox-systems/.local/state/sandbox/logs \
        /home/sandbox-systems/.cache/sandbox/npm \
    && install -o sandbox-systems -g sandbox-systems -m 0600 \
        "${SANDBOX_ROOT}/codex/config.toml" \
        "${CODEX_HOME}/config.toml" \
    && install -o sandbox-systems -g sandbox-systems -m 0600 \
        "${SANDBOX_ROOT}/opencode/opencode.json" \
        "${XDG_CONFIG_HOME}/opencode/opencode.json" \
    && chown -R sandbox-systems:sandbox-systems \
        /home/sandbox-systems \
        "${PROJECT_DIR}"

USER sandbox-systems
WORKDIR ${PROJECT_DIR}

EXPOSE 3000 4321 8080

ENTRYPOINT ["/usr/bin/tini", "--", "/opt/sandbox/entrypoint/start.sh"]
