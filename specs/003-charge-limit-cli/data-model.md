# Data Model: Battery charge limit

## Charge limit (in the battery controller)

Four registers, written only by the firmware method `SRSC`.

| Limit | `0x038F` | `0x07E7` bits 7:6 | `0x07E5` | `0x07E6` |
|---|---|---|---|---|
| 80 | `0x50` | `10` | `0x50` | `0x50` |
| 100 | `0x64` | `00` | `0x5F` | `0x64` |
| unknown | any other combination | | | |

All four must match. Bits 5:0 of `0x07E7` are not part of the limit and are ignored.

**Raw value**: `038F << 24 | 07E7 << 16 | 07E5 << 8 | 07E6`. `0xFFFFFFFF` means the controller did not answer.

## Limit reading

| Field | Values | Rule |
|---|---|---|
| limit | 80, 100, unknown | Decoded from the raw value |
| raw | 32-bit number | Always reported with the limit |
| fresh | true, false | True only if this request read the controller (needs root) |

The kext keeps the last reading. It takes one at load and after every request, including a failed `set`. If a read fails, it deletes the kept reading, so an old value is never shown as the last known one.

## Saved choice

| Property | Value |
|---|---|
| Path | `/Library/Preferences/io.github.baobaoit.chargelimit` |
| Content | `80` or `100`, optionally one final newline; anything else is damaged |
| Owner, mode | root:wheel, 0644 |
| Write | Temporary file in the same directory, `fsync`, `rename` |

State changes:

| From | Event | To |
|---|---|---|
| any | `set` verified and saved | the new value |
| any | `set` refused, failed or not verified | unchanged |
| any | `set` verified, but saving failed | unchanged; the controller holds the new value and the command reports the failure |
| 80 or 100 | macOS starts | unchanged; the value is sent and verified |
| none or damaged | macOS starts | unchanged; nothing is sent |
| any | uninstall | none |
