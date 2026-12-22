# Research: Battery charge limit (80 % / 100 %)

Date: 2026-12-22. Background facts: [battery-charge-limit](../../knowledge/battery-charge-limit.md). DSDT line numbers refer to the local dump `SSDTTime/Results/OEM/DSDT.dsl` (BIOS 317).

## R1 - How macOS reaches the firmware

- **Decision**: Keep the draft's path: CLI -> `BBAsusChargeLimit.kext` -> `SSDT-CHGLIMIT` (`SETL`/`GETL`) -> `ATKD.SRSC` -> EC.
- **Rationale**: `SRSC` is what `WMNB(DEVS, 0x00120057)` calls (DSDT:136633), so it is the vendor's method behind MyASUS (FR-003). Calling it directly skips only the 24-byte buffer decoding and one extra battery notification. Checked for this plan:
  - `SRSC` ends with `Notify (^^PC00.BAT0)`. That device exists and is the real battery (DSDT:132756), so the method does not abort there. `LPCB.BAT0` is a stub with `_STA` = 0.
  - OpenCore applies `Patch` before `Add` ([manual](../../knowledge/opencore-reference/04-acpi.md)), so `_OSI ("Darwin")` in the added SSDT is not renamed to `XOSI`.
  - `CHGL._STA` returns 0 outside Darwin, so Windows sees no new device (FR-011).
- **Alternatives considered**: `WMNB` with a 24-byte buffer (same result, more kext code); AsusSMC fork (forces 80 at start); fixed-80 SSDT (not switchable). The last two were rejected by the owner.

## R2 - Time per change

- **Decision**: No CLI timeout. The firmware's own limits are enough for SC-003 (5 s).
- **Rationale**: Each EC access polls at most 127 times with `Sleep (1)` (DSDT:129223, 129258). A `set` is 10 accesses: 1 probe, 5 in `SRSC`, 4 read back. The nominal worst case is about 1.3 s; real sleeps can be longer, so quickstart measures it.
- **Alternatives considered**: Asynchronous kext request with polling: more code for no gain.

## R3 - Administrator check

- **Decision**: Keep `setProperties` with `kauth_cred_issuser` in the kext. The CLI's `geteuid` check only gives a clearer message.
- **Rationale**: xnu's `is_io_registry_entry_set_properties` passes the call to the driver in the caller's context, so the kext sees the caller's credentials. This enforces FR-005 below the CLI.
- **Alternatives considered**: `IOUserClient` with `clientHasPrivilege`: a larger interface for one number.

## R4 - Recognising a setting

- **Decision**: Match all four registers for both values ([data model](data-model.md)). The draft checks only the mode bits and the stop value for 100.
- **Rationale**: FR-004 and FR-006 need an exact match; a partial match could report 100 for a mixed state.
- **Risk**: If the EC rewrites one of these registers itself, a good `set` would be reported as failed. The raw value is printed, so the first hardware test shows it. Loosen the rule only on that evidence.

## R5 - Saved choice

- **Decision**: Keep a one-line text file. Write it to a temporary file in the same directory, `fsync`, then `rename`. Accept only the exact content `80` or `100` with one optional final newline.
- **Rationale**: The draft opens the file with `"w"`, so a failed write destroys the previous choice (FR-009). It also ignores text after the first line, so some damaged files are accepted (FR-010).
- **Alternatives considered**: NVRAM variable (OpenCore resets can clear it); property list (no benefit for one number).

## R6 - Applying at start, and where the program lives

- **Decision**: Keep the run-once LaunchDaemon. Install the program as `/Library/PrivilegedHelperTools/io.github.baobaoit.chargelimit`, owned by root, and make `/usr/local/bin/chargelimit` a link to it. The daemon runs the root-owned path.
- **Rationale**: On Intel Macs Homebrew makes `/usr/local/bin` writable by the user. A root daemon that runs a file from there would let any user program gain root, which defeats FR-005.
- **Note**: The daemon lives in macOS, not in the EFI. Starting from the unchanged internal EFI runs it without the kext: it waits 30 s, exits 3 and changes nothing.
- **Alternatives considered**: Applying from the kext at load: breaks FR-011. Retrying in the daemon: add only if SC-004 fails.

## R7 - Install and removal without developer tools

- **Decision**: Add `install.sh` with `install` and `uninstall`, packed with the daemon plist in the build result. The Makefile targets call it. `uninstall` runs `set 100` first and stops if that fails; `--force` skips this.
- **Rationale**: The draft needs `make`, which needs the Xcode tools in macOS, and may rebuild the program instead of installing the checked one. FR-014 requires 100 % before removal.
- **Alternatives considered**: `.pkg` installer: signing and receipts add work for a single-machine tool.

## R8 - Remote build

- **Decision**: Use the `macos-26-intel` runner instead of `macos-latest`. After building, run CLI checks that need no kext, list kext dependencies with `kmutil libraries`, and pack a `BUILD-INFO.txt` (commit, Xcode version, SHA-256 of both programs).
- **Rationale**: `macos-latest` is Arm64; `macos-26-intel` is x64 with the target OS (runner-images README, read 2026-12-22). The x86_64 CLI runs there natively. `actions/checkout` and `actions/upload-artifact` v7 are current. The pinned MacKernelSDK commit equals upstream master.
- **Unknown until the first run**: whether `ld -kext` links cleanly, and whether `kmutil libraries` works on the runner. If only the latter fails, make it informational and run it on the laptop.
- **Alternatives considered**: `macos-15-intel` (older OS, fallback); building in macOS (fallback in the spec).

## R9 - Checking the download in Windows (FR-016)

- **Decision**: Before copying to the EFI, check that the run's commit equals the pushed commit and the run succeeded, the hashes match `BUILD-INFO.txt`, the file is a 64-bit x86 kext bundle, and `Info.plist` has the expected ID and version. Download into the git-ignored `tools/charge-limit/build/`.
- **Limit**: The hashes come from the same build, so they detect a damaged download, not a compromised runner.

## R10 - EFI registration

- **Decision**: Add the SSDT last in `ACPI > Add`, and the kext after `UTBMap`, so `ForbiddenItlwm` stays last ([contract](contracts/efi-entries.md)). Limit it to Darwin 25. Apply one edit script to the local config and to the committed placeholder config, using the [existing procedure](../../knowledge/opencore-efi.md).
- **Rationale**: The kext uses only Apple libraries, so its position does not matter to other kexts. The spec covers only Tahoe; the draft README's `MinKernel=20.0.0` would load it on untested versions.

## R11 - Draft review against the spec

| # | Gap in `tools/charge-limit/` or the workflow | Requirement | Fix |
|---|---|---|---|
| G1 | 100 recognised from two of four registers | FR-004, FR-006 | R4 |
| G2 | If `SETL` fails, the cached reading is not refreshed and may be wrong | FR-006 | Kext: always read back after an attempt |
| G3 | Unknown setting read without root is not marked as last known; JSON uses `0` for unknown | FR-006, FR-007 | CLI: mark it; JSON `null` |
| G4 | `+80`, `080` and `" 80"` are accepted | FR-002 | CLI: exact text match |
| G5 | Save is not atomic; damaged files partly accepted | FR-009, FR-010 | R5 |
| G6 | Root daemon runs from a user-writable directory | FR-005 | R6 |
| G7 | Install needs developer tools; removal does not set 100 | FR-014 | R7 |
| G8 | Arm64 runner, no CLI checks, no hashes | FR-016 | R8 |
| G9 | README kernel range and install steps | FR-014 | R7, R10 |

No change needed in `SSDT-CHGLIMIT.dsl`: it compiles with iasl 20251212 with 0 errors and 0 warnings (repeated 2026-12-22).

## Still open: hardware only

These do not block the design; [quickstart](quickstart.md) answers them:

- Does the EC keep all four registers as written (R4)?
- Does charging really stop at 80 % in macOS (SC-001)?
- Does the EC keep the limit after a restart or power-off? The daemon covers both cases.
