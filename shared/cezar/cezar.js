#!/usr/bin/env node
"use strict";

const fs = require("fs");
const net = require("net");
const path = require("path");
const { spawn } = require("child_process");

const workspacePath = process.env.WORKSPACE_PATH || "/workspace";
const publicPort = Number(process.env.CEZAR_PORT || 4321);
const target = Number(process.env.CEZAR_INTERNAL_PORT || 14321);
const cezarVersion = String(process.env.CEZ_VERSION || "0.9.2").trim();
const npmCache =
  process.env.npm_config_cache ||
  process.env.NPM_CONFIG_CACHE ||
  path.join(process.env.SANDBOX_CACHE_DIR || "/var/cache/sandbox", "npm");
const logDir = process.env.SANDBOX_LOG_DIR || "/var/log/sandbox";
const logFile = process.env.CEZAR_LOG_FILE || path.join(logDir, "cezar.log");

if (!/^\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?(?:\+[0-9A-Za-z.-]+)?$/.test(cezarVersion)) {
  throw new Error(
    "CEZ_VERSION must be an exact semantic version, for example 0.9.2",
  );
}

fs.mkdirSync(npmCache, { recursive: true });
fs.mkdirSync(path.dirname(logFile), { recursive: true });
process.env.npm_config_cache = npmCache;

net
  .createServer((client) => {
    const upstream = net.connect(target, "127.0.0.1");
    client.pipe(upstream);
    upstream.pipe(client);
    upstream.on("error", () => client.destroy());
    client.on("error", () => upstream.destroy());
  })
  .listen(publicPort, "0.0.0.0");

const egressCaPassthrough = [
  "SSL_CERT_FILE",
  "CODEX_CA_CERTIFICATE",
  "GIT_SSL_CAINFO",
  "NODE_EXTRA_CA_CERTS",
  "CEZ_AGENT_MODELS_LOCKED",
];
const existingPassthrough = (process.env.CEZ_ENV_PASSTHROUGH || "")
  .split(",")
  .map((s) => s.trim())
  .filter(Boolean);
const cezEnvPassthrough = [
  ...new Set([...existingPassthrough, ...egressCaPassthrough]),
].join(",");

const cezarLogFd = fs.openSync(logFile, "a");
spawn(
  "npx",
  [
    "--yes",
    `cezar-cli@${cezarVersion}`,
    "--port",
    String(target),
    "--no-open",
    "--repo",
    workspacePath,
  ],
  {
    env: {
      ...process.env,
      CEZ_REMOTE: process.env.CEZ_REMOTE ?? "1",
      CEZ_HIDE_TOKEN_METRICS: process.env.CEZ_HIDE_TOKEN_METRICS ?? "1",
      CEZ_ENV_PASSTHROUGH: cezEnvPassthrough,
    },
    stdio: ["ignore", cezarLogFd, cezarLogFd],
    detached: true,
  },
).unref();
