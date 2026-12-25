# Security Policy

## Supported versions

Only the latest `master` commit receives fixes. Releases are tagged from `master`.

## Reporting a vulnerability

Open a private security advisory on GitHub with:

1. Affected target ABI and kernel/Android version
2. Reproducer (rootfs layout + `zproot` command line)
3. Impact (path escape outside rootfs, memory corruption, privilege escalation)

The tracer runs with the privileges of the invoking app user; it does not grant
root. Path translation in `src/path/prefix.zig` is the primary security boundary
— reported escapes are treated as high priority.

Do not include personal data or credentials in reproducers.
