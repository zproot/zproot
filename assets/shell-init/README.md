# Guest shell initialization

`profile.sh` is POSIX `sh` compatible and can be installed as
`/etc/profile.d/zproot.sh` inside a guest rootfs. It sets `PATH`, `TERM`,
`LANG`, a prompt, and shows `/etc/zproot.motd` once per login session.

Install example on Linux:

```bash
cp assets/shell-init/profile.sh /tmp/alpine-rootfs/etc/profile.d/zproot.sh
cp assets/motd/zproot.motd /tmp/alpine-rootfs/etc/zproot.motd
chmod 0644 /tmp/alpine-rootfs/etc/profile.d/zproot.sh /tmp/alpine-rootfs/etc/zproot.motd
```
