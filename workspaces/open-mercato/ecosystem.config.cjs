const path = require("node:path")

const projectDir = process.env.PROJECT_DIR || "/workspace/project"
const sandboxRoot = process.env.SANDBOX_ROOT || "/opt/sandbox"
const stateDir = path.join(
  process.env.HOME || "/home/sandbox-systems",
  ".local",
  "state",
  "sandbox",
)
const postgresDataDir = path.join(stateDir, "postgres")
const postgresSocketDir = postgresDataDir
const postgresHost = process.env.POSTGRES_HOST || "127.0.0.1"
const postgresPort = process.env.POSTGRES_PORT || "5432"
const postgresIsLocal = process.env.POSTGRES_LOCAL !== "false"

const postgresApp = {
  name: "postgres",
  script: `${sandboxRoot}/postgres-init/postgres-server`,
  args: `-D ${postgresDataDir} -h ${postgresHost} -p ${postgresPort} -k ${postgresSocketDir}`,
  interpreter: "none",
  autorestart: true,
  watch: false,
}

const cezarApp = {
  name: "cezar",
  cwd: projectDir,
  script: `${sandboxRoot}/cezar/cezar.js`,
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
      cwd: projectDir,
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
      cwd: projectDir,
      script: `${sandboxRoot}/code-server/code-server.sh`,
      interpreter: "none",
      autorestart: true,
      watch: false,
      env: {
        BIND_ADDR: process.env.BIND_ADDR,
        USER_DATA_DIR: process.env.USER_DATA_DIR,
        PROJECT_DIR: projectDir,
      },
    },
  ],
}
