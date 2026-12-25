# Guest font configuration

`fonts.conf` is a fontconfig fragment for Linux guests running under zproot. It
adds Android's `/system/fonts` directory so terminals and GUI toolkits find a
monospace font, and pins `monospace` to fixed-spacing families.

Install inside a guest rootfs:

```bash
mkdir -p <rootfs>/etc/fonts/conf.d
cp assets/fonts/fonts.conf <rootfs>/etc/fonts/conf.d/60-zproot.conf
fc-cache -f
```

Set `FONTCONFIG_FILE=/etc/fonts/conf.d/60-zproot.conf` when the guest distro
does not load `conf.d` fragments automatically.
