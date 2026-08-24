const workspacePath = process.env.WORKSPACE_PATH
const sandboxRoot = process.env.SANDBOX_LIBEXEC_DIR

module.exports = {
  apps: [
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
        USER_DATA_DIR:
          process.env.USER_DATA_DIR,
        WORKSPACE_PATH: workspacePath,
      },
    },
  ],
};
