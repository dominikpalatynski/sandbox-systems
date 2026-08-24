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

