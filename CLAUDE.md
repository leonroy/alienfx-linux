# alienfx-linux on the Alienware m16 R2

This is the local `tr1xem/alienfx-linux` checkout and CLI build. It is the
preferred tested Linux lighting tool for this machine because it supports both
detected controller generations.

## Detected hardware

- Device 0: `0d62:d2b1`, `DELL Technologies Keyboard`, API v5. This is the
  internal per-key RGB keyboard. Probing light ID 0 physically illuminated a
  keyboard key green.
- Device 1: `187c:0551`, `Alienware AW-ELC`, API v4. This controls the
  trackpad/chassis lighting rather than the keyboard on this machine.

Both devices initially reporting `0 lights` means no light mappings have been
saved; it does not mean the controllers are unsupported.

## Build and inspect

Build with `-DALIENFX_BUILD_CLI=ON`. The CLI is normally
`build/alienfx_cli`. Start with:

```bash
sudo ./build/alienfx_cli status
```

Additional local setup and operating notes may exist in `README.md`,
`ALIENFX_NOTES.md`, `install.sh`, and `alienfx_aliases.sh`; keep those aligned
when changing the local workflow.

## Map lights safely

Probe one keyboard light:

```bash
sudo ./build/alienfx_cli probe --dev 0 --light 0
```

Probe individual API v4 controller lights:

```bash
sudo ./build/alienfx_cli probe --dev 1 --light 0
sudo ./build/alienfx_cli probe --dev 1 --light 1
```

A probed light is only added to mappings when given a name; an empty name skips
it. Avoid `--save` while experimenting because it requests persistence in the
controller hardware. The `reset` command resets supported lighting controllers,
not the laptop or BIOS.

## Effects and limitations

The API v5 keyboard accepts raw global-effect commands through `setglobal`, but
effect-number documentation is incomplete. Treat commands such as
`setglobal 0 3 0` as experimental spectrum/wave tests, not as a stable named
`rainbow` interface.

This project is a technical CLI/SDK rather than a polished GUI. Device and light
names require interactive mapping, and some effects expose raw protocol values.
