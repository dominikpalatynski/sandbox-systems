const workspacePath = process.env.WORKSPACE_PATH || "/workspace"
const sandboxRoot =
  process.env.SANDBOX_LIBEXEC_DIR || "/usr/local/libexec/sandbox"
const postgresDataDir =
  process.env.POSTGRES_DATA_DIR || "/var/lib/sandbox/postgres"
const postgresSocketDir = process.env.POSTGRES_SOCKET_DIR || postgresDataDir
const postgresHost = process.env.POSTGRES_HOST || "127.0.0.1"
const postgresPort = process.env.POSTGRES_PORT || "5432"
const postgresIsLocal = process.env.POSTGRES_LOCAL !== "false"

const postgresApp = {
  name: "postgres",
  script: process.env.POSTGRES_SERVER_BIN || "/usr/local/bin/postgres-server",
  args: `-D ${postgresDataDir} -h ${postgresHost} -p ${postgresPort} -k ${postgresSocketDir}`,
  interpreter: "none",
  autorestart: true,
  watch: false,
}

const cezarApp = {
  name: "cezar",
  cwd: workspacePath,
  script: process.env.CEZAR_SCRIPT || `${sandboxRoot}/cezar.js`,
  interpreter: "node",
  autorestart: true,
  watch: false,
}

module.exports = {
  apps: [
    ...(postgresIsLocal ? [postgresApp] : []),
    cezarApp,
    {
      name: "yarn-dev",
      cwd: workspacePath,
      script: "yarn",
      args: "dev",
      interpreter: "none",
      autorestart: true,
      watch: false,
      env: {
        HOST: process.env.HOST || "0.0.0.0",
        PORT: process.env.PORT || "3000",
        APP_URL: process.env.APP_URL,
        DATABASE_URL: process.env.DATABASE_URL,
        JWT_SECRET: process.env.JWT_SECRET,
        AUTH_SECRET: process.env.AUTH_SECRET,
      },
    },
    {
      name: "code-server",
      cwd: workspacePath,
      script:
        process.env.CODE_SERVER_SCRIPT || `${sandboxRoot}/code-server.sh`,
      interpreter: "none",
      autorestart: true,
      watch: false,
      env: {
        BIND_ADDR: process.env.BIND_ADDR,
        USER_DATA_DIR: process.env.USER_DATA_DIR,
        WORKSPACE_PATH: workspacePath,
      },
    },
  ],
}
