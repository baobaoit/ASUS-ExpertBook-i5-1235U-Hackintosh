# Quickstart: prepare, test, roll back

Contracts: [EFI entries](contracts/efi-entries.md), [test script](contracts/test-script.md). Limits and states: [data model](data-model.md).

Run all load tests on the charger, with other apps closed.

There is one macOS, on the internal SSD. "Internal disk" and "USB" mean which disk's EFI starts it.

## 1. Before any change (macOS, internal disk)

| # | Step | Expected |
|---|---|---|
| 1 | Start macOS from the **internal** disk | It starts. This is the fallback and it has not been tested yet; do not go on without it |
| 2 | System Settings > General > Software Update: turn off automatic installation of macOS updates | Off (FR-015) |
| 3 | `cd /Volumes/OPENCORE` (USB partition; task T005 put the script there), then `sh hctest.sh info` | `feature: not loaded`; write down the CPU name |
| 4 | `sh hctest.sh speed` | 3 times and a median, each run at least 10 s. **Write down the median** |

The internal EFI has the current CPU setup, so step 4 is the comparison value for SC-004.

## 2. EFI (Windows)

Download and check the kext, then apply the [EFI entries](contracts/efi-entries.md).

```sh
gh release download v0.5.1 -R rodgod-rr/IntelHybridCores -D <empty folder>
sha256sum <empty folder>/*.zip                                                   # equals research R10
OpenCore-1.0.8-RELEASE/Utilities/ocvalidate/ocvalidate.exe EFI/OC/config.plist   # exit 0
git ls-files -v EFI/OC/config.plist                                              # S
python scripts/kb_lint.py                                                        # exit 0
```

Also check that every entry exists on disk, and that no real SMBIOS value is staged.

Back up the USB EFI, then update the **USB** disk only, following "Copy to USB" in [opencore-efi](../../knowledge/opencore-efi.md). Copy `hcoff.nsh` to the root of that partition, and `hctest.sh` next to it.

## 3. First start from USB (SC-001, FR-005, FR-007)

| # | Step | Expected |
|---|---|---|
| 1 | Start macOS from USB | Starts normally |
| 2 | `sh hctest.sh info` | `state 1`, selftest `ok`, 2 cores / 4 threads performance, 8 / 8 efficiency, 10 / 12 in total |
| 3 | Activity Monitor > Window > CPU History | 12 graphs: 4 Performance, 8 Efficiency |
| 4 | About This Mac | Same CPU name as in section 1 |

If the state is not 1, follow the state table in the [data model](data-model.md). Save the output of `sysctl debug.hc_stat debug.hc_selftest debug.hc_log` first.

## 4. Placement and speed (SC-002 to SC-004)

```sh
sh hctest.sh place
sh hctest.sh speed <median from section 1>
```

Expected: both exit 0. `BELOW TARGET` is accepted and recorded. Exit 1 means roll back (section 7).

## 5. Devices (SC-007)

Wi-Fi, Bluetooth, trackpad, keyboard, graphics and battery status work as before. A device that stopped working means roll back (section 7).

## 6. Off for one start (US3)

1. In the picker press Space, choose "UEFI Shell", then run `fs0:\hcoff.nsh`. If it is not found, try `fs1:`, `fs2:` and so on.
2. Choose macOS. `sysctl debug.hc_stat` reports an unknown name, and `sysctl kern.bootargs` ends with `-hcoff`.
3. Restart normally: `state 1` is back and `-hcoff` is gone.

## 7. Rollback (SC-006)

Time this once; it must take under 10 minutes. It works from macOS on either disk. The USB EFI partition is `OPENCORE`.

```sh
P=/Volumes/OPENCORE/EFI/OC/config.plist
/usr/libexec/PlistBuddy -c "Print :Kernel:Add:11:BundlePath" -c "Print :Kernel:Add:12:BundlePath" $P
# must print CpuTopologyRebuild.kext, then IntelHybridCores.kext
/usr/libexec/PlistBuddy -c "Set :Kernel:Add:11:Enabled true" -c "Set :Kernel:Add:12:Enabled false" $P
```

Restart from USB: `sh hctest.sh info` prints `feature: not loaded`. Then set the two values back and restart to keep the feature.

If USB does not start at all, start from the internal disk and do the same.

## 8. Stability (SC-005)

1. Start from USB 10 times in a row, at least 3 of them from power-off. Each time `sysctl debug.hc_stat` shows `state 1`. A failed start sets the count back to 0.
2. Use the laptop normally for 2 hours: no crash, no freeze, and no new panic report.

After the first crash, freeze or failed start, save the panic report and do both steps again from 0, once. If it happens again, roll back (section 7).

## 9. macOS updates (US4)

- **Before**: install a version only if the "Compatibility" section of the [upstream README](https://github.com/rodgod-rr/IntelHybridCores#compatibility) lists it. Also follow the update rule in [kexts](../../knowledge/kexts.md) (`-btleadv`).
- **After**: `sh hctest.sh info`, and compare with section 3.

## 10. Record

Write the results as `[V date]` facts in `knowledge/cpu-cores.md`, and update `kexts` and `opencore-efi`. The feature is finished when sections 3 to 8 pass. Copying it to the internal disk is a later step.
