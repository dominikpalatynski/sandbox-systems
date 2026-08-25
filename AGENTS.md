# sandbox-systems

This repository contains definitions for developer environments running as
sandboxes. Each workspace describes a specific stack, `shared/` contains
reusable components, and `runtime/` contains integrations with different
sandbox runtimes and providers.

## Project structure

```text
.
├── workspaces/                 definitions of individual sandboxes
│   ├── next-app/
│   ├── open-mercato/
│   └── react-app/
├── shared/                     shared scripts and components
│   ├── cezar/
│   ├── code-server/
│   ├── codex/
│   └── postgres/
├── runtime/                    support for different sandbox runtimes
│   └── daytona/
└── Makefile
```

- `workspaces/<name>/` — image definition, PM2 process configuration,
  startup scripts, and project seed for one sandbox stack.
- `shared/` — components copied into the sandbox image and reused by multiple
  workspaces.
- `runtime/<provider>/` — provider-specific integration, such as Daytona
  snapshot creation and startup.

## Greenfield path contract

Every sandbox exposes exactly two repository-defined path roots:

```text
SANDBOX_ROOT=/opt/sandbox
PROJECT_DIR=/workspace/project
```

All platform paths are derived from `SANDBOX_ROOT`. All application paths are
derived from `PROJECT_DIR`. Do not introduce a separate environment variable
for a child path such as a process configuration file, seed directory, or
libexec directory.

The platform bundle is deliberately simple and has no compatibility symlinks:

```text
/opt/sandbox/
├── entrypoint/
│   └── start.sh
├── postgres-init/
│   ├── postgres-init.sh
│   ├── postgres-init-db.sh
│   ├── postgres-server
│   ├── postgres-initdb
│   └── postgres-pg-ctl
├── seed-src-code/
│   └── seed-src-code.sh
├── cezar/
│   └── cezar.js
├── code-server/
│   ├── bin/
│   └── code-server.sh
├── pm2/
├── opencode/
│   ├── bin/
│   └── opencode.json
├── codex/
│   └── config.toml
├── seeds/
│   └── <workspace-name>/
└── ecosystem.config.cjs
```

Do not reintroduce the previous platform paths:

```text
/etc/sandbox
/usr/local/libexec/sandbox
/usr/local/share/sandbox
```

The image entrypoint is always `/opt/sandbox/entrypoint/start.sh`. It runs the
platform hooks and starts PM2 with `/opt/sandbox/ecosystem.config.cjs`, using
the two root variables above.

## Runtime directories

| Directory | Contents |
|---|---|
| `/opt/sandbox/` | Immutable platform bundle: binaries, hooks, entrypoint, defaults, and seeds |
| `/workspace/project/` | User project files and the active application workspace |
| `/home/sandbox-systems/.config/` | User-level tool configuration |
| `/home/sandbox-systems/.cache/` | Disposable package and tool caches |
| `/home/sandbox-systems/.local/bin/` | User-installed command-line tools |
| `/home/sandbox-systems/.local/state/sandbox/` | Persistent sandbox state, PostgreSQL data, and logs |
| `/run/` | Ephemeral runtime files when a service needs them |
| `/tmp/` | Short-lived build and download artifacts |

The platform bundle is built into the image and is not modified during normal
sandbox startup. Project files, user configuration, cache, and state are the
writable layers.

## Service startup

The startup sequence is:

```text
/opt/sandbox/entrypoint/start.sh
  ├── $SANDBOX_ROOT/postgres-init/postgres-init.sh
  ├── $SANDBOX_ROOT/seed-src-code/seed-src-code.sh
  └── $SANDBOX_ROOT/pm2/bin/pm2-runtime \
        $SANDBOX_ROOT/ecosystem.config.cjs
```

Each `workspaces/<name>/ecosystem.config.cjs` derives service paths from
`PROJECT_DIR` and `SANDBOX_ROOT`. Service-specific values such as ports,
database URL, and feature flags remain ordinary application environment
variables; they are not path-root variables.

## Configuration and seed rules

- `workspaces/<name>/ecosystem.config.cjs` is copied to
  `$SANDBOX_ROOT/ecosystem.config.cjs`.
- `workspaces/<name>/seed-src-code.sh` is copied to
  `$SANDBOX_ROOT/seed-src-code/seed-src-code.sh`.
- The immutable project seed is stored at
  `$SANDBOX_ROOT/seeds/<workspace-name>/`.
- Codex and OpenCode templates are stored under `$SANDBOX_ROOT/codex/` and
  `$SANDBOX_ROOT/opencode/`, then installed into the sandbox user's home.
- Do not place platform scripts in the project directory or application
  secrets in the image seed.

## Working with the repository

Before changing a workspace, inspect its Dockerfile, ecosystem configuration,
startup script, and seed script together. Keep the three workspace images
consistent with the greenfield path contract. Validate shell scripts with
`bash -n`; validate JavaScript process configurations with Node; and build the
affected Docker image when Docker is available.
