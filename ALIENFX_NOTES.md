# Local AlienFX notes

## Installed command

- Source build: tag `v1.2.0`, commit `465d4a395d1da6465aa50ad76b83fb2e0517f4b6`.
- Root-owned command: `/usr/local/sbin/alienfx_cli`.
- Aliases: `alienfx_aliases.sh`.
- After building the CLI, run `sudo ./install.sh` to install it and its
  passwordless sudo rule, enable the boot service, and install the resume hook.
- Mappings: `${XDG_DATA_HOME:-$HOME/.local/share}/alienfx/mappings.json`.
- `--save` writes a persistent hardware profile; the local aliases intentionally
  do not expose save shortcuts.

## Devices and confirmed lights

- Keyboard controller: Dell/Darfon, `0d62:d2b1`, API v5.
- Chassis controller: Alienware AW-ELC, `187c:0551`, API v4.
- AW-ELC light 0: trackpad.
- AW-ELC light 2: lid logo.
- AW-ELC light 4: power button.

The shell helpers and boot preset look up active controllers by USB ID.

## Confirmed behavior

- Keyboard rainbow: global effect type 3 with no colors.
- Keyboard red Night Rider: global effect type 10 with red supplied as BGR.
- Keyboard static red, green, blue, off, and arbitrary RGB are exposed by local
  aliases/helpers.
- API v5 `setglobal` swaps red and blue because `Afx_colorcode` takes BGR;
  visible red therefore requires CLI color input `0 0 255`.
- AW-ELC `setone` uses normal RGB order.
- Trackpad and lid aliases use static colors only.
- `afx-defaults` matches the boot preset: keyboard rainbow and visible RGB
  `0,200,255` for the trackpad and lid logo. Both leave the power button under
  firmware control so it can indicate battery status.
- AW-ELC effects can be written to the controller's active and startup profiles
  with the CLI's explicit `--save` flag.

## Safety

Do not run `alienfx_cli probe` with this libusb build. It can detach the
internal keyboard driver and leave the keyboard unusable until reboot. This is
tracked in <https://github.com/tr1xem/alienfx-linux/issues/13>.
