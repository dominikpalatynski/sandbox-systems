# sandbox-systems

This repository contains definitions for developer environments running as
sandboxes. Each workspace describes a specific stack, `shared/` contains
reusable components, and `runtime/` contains integrations with different
sandbox runtimes and providers.

## Project structure

```text
.
├── workspaces/                 definitions of individual sandboxes
│   └── react-app/              example React workspace
│       ├── Dockerfile
│       ├── ecosystem.config.cjs
│       └── start.sh
├── shared/                     shared scripts and components
│   ├── code-server/
│   │   └── code-server.sh
│   └── postgres/
│       ├── postgres-init.sh
│       └── postgres-init-db.sh
├── runtime/                    support for different sandbox runtimes
│   └── daytona/
│       └── build-snapshot.sh
└── Makefile
```

- `workspaces/<name>/` — everything related to one workspace: the image,
  process configuration, startup scripts, and project seed.
- `shared/` — code used by multiple workspaces.
- `runtime/<provider>/` — code specific to a runtime or provider, such as
  Daytona.

## What is inside a sandbox?

The main directories are:

| Directory | Contents | Example |
|---|---|---|
| `/etc/sandbox/` | platform configuration, such as processes and ports | `processes.cjs` |
| `/workspace/project/` | user project files | `src/App.tsx`, `main.go` |
| `/usr/local/libexec/sandbox/` | internal scripts that start services | `start-app` |
| `/usr/local/bin/` | commands available to the user | `code-server` |
| `/usr/local/share/sandbox/` | immutable seeds and templates | `seeds/react-app/` |
| `/home/workspace/` | user settings and tool data | `.config/`, `.cache/` |
| `/var/lib/sandbox/` | persistent platform state | `state.json` |
| `/var/cache/sandbox/` | disposable cache | downloaded package or index |
| `/var/log/sandbox/` | file-based logs, only when needed | `app.log` |
| `/run/sandbox/` | temporary PIDs, sockets, and status files | `app.pid` |
| `/opt/<name>/` | complete applications distributed as bundles | `/opt/code-server/` |
| `/tmp/` | short-lived temporary files | `build.tar.gz` |
