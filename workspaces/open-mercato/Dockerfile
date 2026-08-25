FROM node:24-bookworm-slim

ARG PM2_VERSION=7.0.3
ARG CODE_SERVER_VERSION=4.96.4
ARG CODEX_VERSION=latest
ARG CEZ_VERSION=0.9.2
ARG YARN_VERSION=4.12.0
ARG CREATE_MERCATO_APP_VERSION=develop
ARG TARGETARCH

ENV DEBIAN_FRONTEND=noninteractive \
    BIND_ADDR=0.0.0.0:8080 \
    HOST=0.0.0.0 \
    USER_DATA_DIR=/home/sandbox-systems/.local/share/code-server \
    CODEX_HOME=/home/sandbox-systems/.codex \
    XDG_CONFIG_HOME=/home/sandbox-systems/.config \
    WORKSPACE_PATH=/workspace \
    PROCESSES_FILE=/etc/sandbox/ecosystem.config.cjs \
    WORKSPACE_SEED_DIR=/usr/local/share/sandbox/seeds/open-mercato \
    PROJECT_DIR=/workspace \
    SANDBOX_STATE_DIR=/var/lib/sandbox \
    SANDBOX_CACHE_DIR=/var/cache/sandbox \
    SANDBOX_LOG_DIR=/var/log/sandbox \
    SANDBOX_RUN_DIR=/run/sandbox \
    SANDBOX_CONFIG_DIR=/etc/sandbox \
    SANDBOX_LIBEXEC_DIR=/usr/local/libexec/sandbox \
    POSTGRES_DATA_DIR=/var/lib/sandbox/postgres \
    POSTGRES_SOCKET_DIR=/var/lib/sandbox/postgres \
    POSTGRES_HOST=127.0.0.1 \
    POSTGRES_PORT=5432 \
    POSTGRES_USER=postgres \
    POSTGRES_DB=app \
    DATABASE_URL=postgresql://postgres@127.0.0.1:5432/app \
    POSTGRES_LOCAL=true \
    APP_URL=http://localhost:3000 \
    JWT_SECRET=sandbox-open-mercato-dev-secret \
    AUTH_SECRET=sandbox-open-mercato-dev-auth-secret \
    CEZ_HOME=/home/sandbox-systems/.cezar \
    CEZ_VERSION=${CEZ_VERSION} \
    CEZAR_PORT=4321 \
    CEZAR_INTERNAL_PORT=14321

RUN mkdir -p \
        "${SANDBOX_CONFIG_DIR}" \
        "${PROJECT_DIR}" \
        "$(dirname "${WORKSPACE_SEED_DIR}")" \
        "${SANDBOX_STATE_DIR}" \
        "${SANDBOX_CACHE_DIR}" \
        "${SANDBOX_LOG_DIR}" \
        "${SANDBOX_RUN_DIR}" \
        "${SANDBOX_LIBEXEC_DIR}"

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
    && install -m 0755 /root/.opencode/bin/opencode /usr/local/bin/opencode \
    && rm -rf /root/.opencode

RUN postgres_bin_dir="$(dirname "$(find /usr/lib/postgresql -type f -name postgres -print -quit)")" \
    && ln -s "${postgres_bin_dir}/postgres" /usr/local/bin/postgres-server \
    && ln -s "${postgres_bin_dir}/initdb" /usr/local/bin/postgres-initdb \
    && ln -s "${postgres_bin_dir}/pg_ctl" /usr/local/bin/postgres-pg-ctl

RUN npm install --global --unsafe-perm=true \
        "pm2@${PM2_VERSION}" \
        "@openai/codex@${CODEX_VERSION}" \
    && corepack enable \
    && mkdir -p /opt/corepack \
    && COREPACK_HOME=/opt/corepack corepack prepare "yarn@${YARN_VERSION}" --activate

ENV COREPACK_HOME=/opt/corepack

RUN curl --fail --silent --show-error --location \
        "https://github.com/coder/code-server/releases/download/v${CODE_SERVER_VERSION}/code-server-${CODE_SERVER_VERSION}-linux-${TARGETARCH}.tar.gz" \
        --output /tmp/code-server.tar.gz \
    && tar -xzf /tmp/code-server.tar.gz -C /opt \
    && ln -s \
        "/opt/code-server-${CODE_SERVER_VERSION}-linux-${TARGETARCH}/bin/code-server" \
        /usr/local/bin/code-server \
    && rm /tmp/code-server.tar.gz

# Generate the Open Mercato workspace in a clean directory and install its
# Yarn 4 dependencies into the immutable seed copied into new sandboxes.
RUN npx --yes "create-mercato-app@${CREATE_MERCATO_APP_VERSION}" \
        "${WORKSPACE_SEED_DIR}" \
        --skip-agentic-setup \
        --no-init-git \
    && cp "${WORKSPACE_SEED_DIR}/.env.example" "${WORKSPACE_SEED_DIR}/.env" \
    && cd "${WORKSPACE_SEED_DIR}" \
    && yarn install \ 
    && yarn generate

COPY shared/code-server/code-server.sh ${SANDBOX_LIBEXEC_DIR}/code-server.sh
COPY shared/cezar/cezar.js ${SANDBOX_LIBEXEC_DIR}/cezar.js
COPY shared/postgres/postgres-init.sh ${SANDBOX_LIBEXEC_DIR}/postgres-init.sh
COPY shared/postgres/postgres-init-db.sh ${SANDBOX_LIBEXEC_DIR}/postgres-init-db.sh
COPY workspaces/open-mercato/start.sh ${SANDBOX_LIBEXEC_DIR}/start.sh
COPY workspaces/open-mercato/seed-src-code.sh ${SANDBOX_LIBEXEC_DIR}/seed-src-code.sh
COPY workspaces/open-mercato/ecosystem.config.cjs ${SANDBOX_CONFIG_DIR}/ecosystem.config.cjs
COPY shared/codex/config.toml ${SANDBOX_CONFIG_DIR}/codex.config.toml
COPY shared/opencode/opencode.json ${SANDBOX_CONFIG_DIR}/opencode.json

RUN chmod 0755 \
        ${SANDBOX_LIBEXEC_DIR}/code-server.sh \
        ${SANDBOX_LIBEXEC_DIR}/cezar.js \
        ${SANDBOX_LIBEXEC_DIR}/postgres-init.sh \
        ${SANDBOX_LIBEXEC_DIR}/postgres-init-db.sh \
        ${SANDBOX_LIBEXEC_DIR}/seed-src-code.sh \
        ${SANDBOX_LIBEXEC_DIR}/start.sh \
    && chmod 0644 \
        "${SANDBOX_CONFIG_DIR}/ecosystem.config.cjs" \
        "${SANDBOX_CONFIG_DIR}/codex.config.toml" \
        "${SANDBOX_CONFIG_DIR}/opencode.json" \
    # node:bookworm-slim already provides UID/GID 1000; reuse it so the image
    # matches the user identity used by the Vercel sandbox.
    && groupmod --new-name sandbox-systems node \
    # The target home may already exist in a runtime-provided base image, so
    # update the account path without asking usermod to move the directory.
    && usermod --login sandbox-systems --home /home/sandbox-systems node \
    && mkdir -p "${USER_DATA_DIR}" "${CODEX_HOME}" "${CEZ_HOME}" "${XDG_CONFIG_HOME}/opencode" \
    && install -o sandbox-systems -g sandbox-systems -m 0600 \
        "${SANDBOX_CONFIG_DIR}/codex.config.toml" \
        "${CODEX_HOME}/config.toml" \
    && install -o sandbox-systems -g sandbox-systems -m 0600 \
        "${SANDBOX_CONFIG_DIR}/opencode.json" \
        "${XDG_CONFIG_HOME}/opencode/opencode.json" \
    && chown -R sandbox-systems:sandbox-systems \
        /home/sandbox-systems \
        "${PROJECT_DIR}" \
        "${SANDBOX_STATE_DIR}" \
        "${SANDBOX_CACHE_DIR}" \
        "${SANDBOX_LOG_DIR}" \
        "${SANDBOX_RUN_DIR}"

USER sandbox-systems
WORKDIR ${WORKSPACE_PATH}

EXPOSE 3000 4321 8080

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/libexec/sandbox/start.sh"]
