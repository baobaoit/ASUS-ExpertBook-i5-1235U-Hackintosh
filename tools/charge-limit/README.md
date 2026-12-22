# BBAsusChargeLimit - battery limit 80 or 100 % for ASUS B1402CBA on macOS

`chargelimit` (CLI) -> `BBAsusChargeLimit.kext` -> `SSDT-CHGLIMIT` -> EC. Background and register facts: [battery-charge-limit](../../knowledge/battery-charge-limit.md).

Only 80 and 100: the two values ASUS' own firmware method (`SRSC`) handles. All writes go through it.
Never load together with AsusSMC (it also sets the limit).

## Build
**From Windows:** the kext needs Apple's linker, so GitHub Actions builds it (`.github/workflows/charge-limit.yml`).
Push a branch that contains this folder, then download and check the result:
[quickstart section 1](../../specs/003-charge-limit-cli/quickstart.md), [contents](../../specs/003-charge-limit-cli/contracts/build-artifact.md).

**In macOS:**
```sh
xcode-select --install          # once
cd tools/charge-limit && make
kmutil libraries -p build/BBAsusChargeLimit.kext   # should list no unresolved symbols
```

## Install
1. EFI: compile `acpi/SSDT-CHGLIMIT.dsl` with iasl, copy the `.aml` and `BBAsusChargeLimit.kext` to `EFI/OC/`, and add
   [these two entries](../../specs/003-charge-limit-cli/contracts/efi-entries.md) (Darwin 25 only). Run `ocvalidate`, then boot from the **USB** first.
   The kext only reads the EC until you use `set`.
2. macOS, from the unpacked build result; needs no developer tools:
```sh
sudo sh install.sh install
```
This installs the root-owned program `/Library/PrivilegedHelperTools/io.github.baobaoit.chargelimit`, the link
`/usr/local/bin/chargelimit`, and a LaunchDaemon that applies the saved limit at each start.
(`make install` runs the same script on `build/`.)

First test, in order: [quickstart sections 3-7](../../specs/003-charge-limit-cli/quickstart.md).

## Use
```sh
sudo chargelimit get            # limit + raw EC registers
sudo chargelimit set 80         # or 100; verified in the EC, then saved
chargelimit get --json          # {"limit":80,"raw":"50805050","fresh":false}; last known value without sudo
```
With 80 set, macOS shows about **84 %** and "not charging". This is normal: the real charge is about 80 %. To see it:
```sh
ioreg -rw0 -c AppleSmartBattery | awk -F' = ' '/^ *"CurrentCapacity"/{c=$2} /^ *"MaxCapacity"/{m=$2} END{printf "%.1f%%\n",100*c/m}'
```
JSON `limit` is `null` for an unknown setting. Exit codes and output: [contract](../../specs/003-charge-limit-cli/contracts/cli.md).

## For the app
Run the CLI, or call IOKit directly: service class `BBAsusChargeLimit`, read properties `ChargeLimit` (0 = unknown; the CLI prints `null` in JSON) and
`ECRaw`, write `SetChargeLimit` (number 80 or 100) with `IORegistryEntrySetCFProperty`. Writing needs root, so the app
needs a privileged helper (`SMAppService` daemon).

## Remove
`sudo sh install.sh uninstall` sets 100 first and stops if that fails, because the EC may keep its last limit
(`--force` skips this step). Then disable the kext and SSDT entries in the EFI.
