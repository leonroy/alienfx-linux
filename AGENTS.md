# AlienFX on the Alienware m16 R2

See [ALIENFX_NOTES.md](ALIENFX_NOTES.md) for hardware IDs, confirmed light
mappings, and lighting behavior. Build with `-DALIENFX_BUILD_CLI=ON` and
inspect with `sudo ./build/alienfx_cli status`. A device can report zero
lights when it has no saved mappings.

Avoid `alienfx_cli probe` with this libusb build. It can detach the internal
keyboard driver until reboot. Use the confirmed light IDs in the setup notes.
Avoid `--save` when testing temporary lighting changes.

Keep `afx-defaults` and the boot preset in sync. Earlier manual defaults
overrode the power-button colors and interfered with its battery status
indicators. Leave the power button under firmware control in both presets.
