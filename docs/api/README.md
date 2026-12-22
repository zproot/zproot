# CLI contract

zproot has no library API. The interface is the command line and the exit
status.

## Options

| Option | Meaning |
|--------|---------|
| `--rootfs <path>` | Absolute, normalized host path used as guest `/` |
| `--loader <path>` | Path to `zproot-loader`; enables `PT_INTERP` rewriting |

## Positional arguments

The first argument after the options is the guest program. All remaining
arguments go to the guest unchanged.

## Environment written to the guest

| Variable | Set when | Value |
|----------|----------|-------|
| `ZPROOT_REAL_INTERP` | A dynamic binary is executed with `--loader` | Host path of the ELF interpreter, prefixed with the rootfs |

The loader reads `ZPROOT_REAL_INTERP`, maps the interpreter, updates
`AT_BASE` and jumps to it.

## Exit status

The tracer prints the child exit code and exits. A child that fails to run
exits with `127`; a loader that rejects its input exits with `126` or `127`.
