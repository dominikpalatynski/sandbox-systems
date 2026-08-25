# sandbox-systems

`sandbox-systems` provides a consistent foundation for running experiments in
isolated development sandboxes.

The project standardizes workspace definitions, provides shared tools and
startup components, and separates provider-specific runtime integration. This
makes it possible to create repeatable, preconfigured environments and run the
same workspace across different sandbox providers.

## Repository layout

- `workspaces/` — definitions and seeds for specific sandbox environments.
- `shared/` — reusable scripts and components shared by multiple workspaces.
- `runtime/` — integrations for sandbox providers such as Daytona.

## Sandbox path contract

Each image uses two repository-defined path roots:

```text
SANDBOX_ROOT=/opt/sandbox
PROJECT_DIR=/workspace/project
```

The immutable platform bundle lives directly under `SANDBOX_ROOT`, including
the entrypoint, service hooks, binaries, process configuration, and workspace
seeds. The active user project lives under `PROJECT_DIR`. Platform paths are
derived from `SANDBOX_ROOT`; application paths are derived from `PROJECT_DIR`.
