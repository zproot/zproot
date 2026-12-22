# Security policy

## Report a vulnerability

Do not open a public issue. Use GitHub private vulnerability reporting:

1. Open the Security tab of this repository.
2. Select "Report a vulnerability".
3. Describe the problem, the affected architecture, and a reproduction.

## Scope

The tracer runs with the same privileges as the calling app. A bug that
lets a guest escape the rootfs prefix, or that lets a traced program change
host files outside `--rootfs`, is in scope.

## Out of scope

- Bugs that need real root or a custom kernel
- Bugs in Android itself or in guest distribution packages
- Reports about the upstream proot projects
