# Optional LZ4 ZRAM for AX3600

The v1.0.1 and v1.0.1-test feeds include signed ZRAM packages for kernel ABI
`6.18.64~3278b4a46e5403da41e6194c372160d7-r1`.
v1.0.2 uses the v1.0.1 feed. Firmware manifests are unchanged.

```sh
apk update
apk add zram-swap
/etc/init.d/zram status
```

The package enables and starts a 256 MiB LZ4 swap device. The device owner confirmed installation, module loading and active LZ4 swap on the AX3600. The source archive includes module sources, Kbuild, the init script and package recipes. No signing key is included.
