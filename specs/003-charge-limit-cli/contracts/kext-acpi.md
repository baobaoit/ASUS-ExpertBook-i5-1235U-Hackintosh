# Contract: kext and ACPI

## `BBAsusChargeLimit.kext` (`io.github.baobaoit.BBAsusChargeLimit`)

IOService class `BBAsusChargeLimit`, matched on the ACPI device `CHGL0000`.

| Property | Direction | Type | Meaning |
|---|---|---|---|
| `ChargeLimit` | read | number | 80, 100, or 0 for unknown. Missing if the last read failed |
| `ECRaw` | read | number | Raw value. Missing if the last read failed |
| `SetChargeLimit` | write, root | number | 80 or 100: set and verify |
| `Refresh` | write, root | any | Read the controller again |

| Result | When |
|---|---|
| `kIOReturnSuccess` | Done; for a set, all four registers match |
| `kIOReturnNotPrivileged` | Caller is not root (checked before the value) |
| `kIOReturnBadArgument` | Not a number, or not 80 or 100 |
| `kIOReturnUnsupported` | Neither key is present |
| `kIOReturnTimeout` | Controller did not answer |
| `kIOReturnIOError` | Controller did not keep the value |

Invariants:

- Loading only reads. The kext writes nothing without a `SetChargeLimit` request.
- Requests run one at a time.
- Without `SETL` and `GETL` the kext does not start, and the CLI returns 3.

## `SSDT-CHGLIMIT` (`\_SB.CHGL`)

| Method | Argument | Returns |
|---|---|---|
| `_STA` | none | `0x0F` on Darwin when the firmware methods exist, otherwise 0 |
| `GETL` | none | Raw value, or `0xFFFFFFFF` on timeout |
| `SETL` | 80 or 100 | 0 sent, 1 bad value (nothing written), 2 controller not answering (nothing written) |

`SETL` writes only through `\_SB.ATKD.SRSC`.
