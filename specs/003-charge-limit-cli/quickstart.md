# Quickstart: build, install, test, remove

Contracts: [command](contracts/cli.md), [kext and ACPI](contracts/kext-acpi.md), [EFI entries](contracts/efi-entries.md), [build result](contracts/build-artifact.md).

## 1. Build (Windows)

Before the first push: scan the changes for secrets, and tell the owner that the source becomes public.

```sh
git push -u origin 003-charge-limit-cli
gh run list -w charge-limit -b 003-charge-limit-cli --json databaseId,headSha,conclusion
gh run download <run-id> -n charge-limit -D tools/charge-limit/build
tar -xzf tools/charge-limit/build/charge-limit.tar.gz -C tools/charge-limit/build
gh run download <run-id> -n charge-limit-tests -D tools/charge-limit/build
tar -xzf tools/charge-limit/build/charge-limit-tests.tar.gz -C tools/charge-limit/build
```

Expected: `conclusion` is `success`, `headSha` equals `git rev-parse HEAD`, and `sha256sum` of all three programs matches `BUILD-INFO.txt`.

## 2. EFI (Windows)

Compile the SSDT with `SSDTTime/Scripts/iasl.exe` (0 errors, 0 warnings). Copy the `.aml` and the kext into `EFI/OC/`, and add the two entries.

```sh
OpenCore-1.0.8-RELEASE/Utilities/ocvalidate/ocvalidate.exe EFI/OC/config.plist   # exit 0
git ls-files -v EFI/OC/config.plist                                              # S
python scripts/kb_lint.py                                                        # exit 0
```

Also check that every entry exists on disk, and that no real SMBIOS value is staged.

The owner then copies the EFI to the **USB** disk only, following "Copy to USB" in [opencore-efi](../../knowledge/opencore-efi.md). Copy the unpacked build result too.

## 3. First start from USB (macOS)

| # | Step | Expected |
|---|---|---|
| 0 | Only if `kmutil libraries` failed on the runner: start from the internal disk and run `kmutil libraries -p BBAsusChargeLimit.kext` | No unresolved symbols; otherwise do not start from USB |
| 1 | Start macOS; `kmutil showloaded \| grep -i chargelimit` | Starts normally, kext listed |
| 2 | `sudo ./chargelimit get` | A limit and a raw value. **Write down the raw value** |
| 3 | `sudo sh install.sh install` | No errors; no limit set yet, so nothing changes |
| 4 | `time sudo chargelimit set 80`, then `set 100` | Both verified, each under 5 s (SC-003) |
| 5 | `chargelimit get`, then `chargelimit get --json` | `limit: 100% (last known; use sudo to re-read)`; then `"limit":100`, `"fresh":false` |

If step 4 says the controller did not keep the value, record `EC:` from `sudo chargelimit get` and see research R4 before going on.

## 4. Refused input (SC-005)

Set 80. Run `sudo chargelimit set` with `79`, `85`, `101`, `abc` and `080`: each exits 2. Run `chargelimit set 100` without sudo: exits 4. Afterwards `sudo chargelimit get` and the saved choice still say 80.

To check the kext without the command, run `./rootcheck`, then `sudo ./rootcheck`. Both exit 0, and the limit and saved choice do not change.

## 5. Charging (SC-001, SC-002)

Percentages here are real charge, not what macOS displays (84 % shown = 79.6 % real). Command: "Use" in the [README](../../tools/charge-limit/README.md).

1. With the battery below 78 %, set 80 and connect AC power. Watch the real charge: charging stops near 80 %, and stays between 78 % and 82 % for 2 hours.
2. Set 100: charging continues past 82 % and reaches at least 99 %.

## 6. Restarts (SC-004, SC-006)

1. Set 80. Restart 3 times and power off fully 2 times, always from USB. Each time, within 1 minute of login, `sudo chargelimit get` shows 80, and there is no new panic report.
2. Set 100 and restart: it still shows 100.
3. Set 80 in macOS. Start Windows from the BIOS boot menu, never through OpenCore, and let MyASUS set 100: it still works as before. Then start macOS: it shows 80.
4. Put `85` in the saved choice and restart. `sudo launchctl print system/io.github.baobaoit.chargelimit` shows last exit code 1, and the limit is not changed by the feature. Then set 80 again.

## 7. Way back and removal (SC-007)

1. Start from the internal disk: macOS works as before, and `chargelimit get` exits 3.
2. Start from USB and run `sudo sh install.sh uninstall`. It sets 100 first.
3. Set both EFI entries on the USB disk to `Enabled=false` and restart. The kext is not listed, no `chargelimit` job exists, and the battery reaches at least 99 %.
4. Turn the entries on again and reinstall to keep the feature.

## 8. Record

Add the results as `[V date]` facts to [battery-charge-limit](../../knowledge/battery-charge-limit.md), and update `kexts`, `acpi-ssdts` and `opencore-efi`. The feature is finished when sections 3 to 7 pass from USB.
