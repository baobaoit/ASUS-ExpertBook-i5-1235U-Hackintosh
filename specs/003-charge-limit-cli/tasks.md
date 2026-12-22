---

description: "Task list for the 80/100 % battery charge limit (SSDT + kext + CLI)"
---

# Tasks: Battery charge limit (80 % / 100 %) with a command-line control

**Input**: Design documents from `specs/003-charge-limit-cli/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/, quickstart.md

**Tests**: The build contract requires CLI checks without the kext, so `tests/cli.sh` is included and grows with each story. Everything that needs the kext is an owner test on the laptop (Phase 8).

**Organization**: Phases 3-6 hold each story's source changes. The remote build, the EFI and the hardware tests serve all stories at once, so they are Phases 7-8, as in the plan: one push, one EFI update, one test session.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependency on an unfinished task)
- **[Story]**: The user story the task belongs to (US1-US4)
- Paths are repo-relative. `$TMP` is the session scratchpad; never put scratch files in the repo.
- **OWNER**: done by the owner on the laptop. An agent must not mark it done without the owner's result.

**Safety rules for every task**

- `EFI/OC/config.plist` is skip-worktree and holds real SMBIOS values. Never `git add` it or print its `PlatformInfo` values.
- Stage files by name, never with `git add -A`.
- Do not use the `baobaoit` EFI or `USB.OC.EFI-BACKUP` as a reference.
- Do not change the internal disk's EFI.
- End commit messages with `Co-Authored-By: Claude <noreply@anthropic.com>`.

---

## Phase 1: Setup

**Purpose**: Confirm the starting point.

- [X] T001 Confirm the baseline against `EFI/OC/config.plist` and save it to `$TMP/baseline.txt`: branch is `003-charge-limit-cli`; `git ls-files -v EFI/OC/config.plist` shows `S`; `OpenCore-1.0.8-RELEASE/Utilities/ocvalidate/ocvalidate.exe` exits 0; the counts equal the "before" numbers in contracts/efi-entries.md. Stop and report if any differ.

---

## Phase 2: Foundational (blocks all stories)

**Purpose**: The kext every story talks to, and the build that proves it links.

- [X] T002 [P] In `tools/charge-limit/kext/BBAsusChargeLimit.cpp`, make `decode()` match all four registers for both values (G1, research.md R4). Definitions: `data-model.md` `Charge limit.0x038F`, `data-model.md` `Charge limit.0x07E7 bits 7:6`, `data-model.md` `Charge limit.0x07E5`, `data-model.md` `Charge limit.0x07E6`.
- [X] T003 In `tools/charge-limit/kext/BBAsusChargeLimit.cpp`, make `apply()` call `refresh()` after every `SETL` attempt, including when `evaluateInteger` fails or the status is not 0 (G2). Return the `SETL` error first if there is one, then the read error, then `kIOReturnIOError` on a mismatch. Keep every result in contracts/kext-acpi.md, and still write nothing at load. Depends on T002.
- [X] T004 [P] Create `tools/charge-limit/tests/cli.sh` (POSIX sh, takes the program path as its argument): a helper that runs a command, compares its exit code, prints each mismatch and makes the script exit 1 at the end. First refuse to run if the `BBAsusChargeLimit` service is present (`ioreg -c BBAsusChargeLimit`) or `/Library/Preferences/io.github.baobaoit.chargelimit` exists, so it can never change a real limit or saved choice. First case: no arguments exits 2.
- [X] T005 Update `.github/workflows/charge-limit.yml` per contracts/build-artifact.md (G8, research.md R8): runner `macos-26-intel`; run `sh tests/cli.sh build/chargelimit` after `make`; run `kmutil libraries -p build/BBAsusChargeLimit.kext` as an informational step (`continue-on-error: true`); write `build/BUILD-INFO.txt` (commit, Xcode version, SHA-256 of both programs) and pack it. Keep the read-only permission and the existing `file` and `nm` checks. Depends on T004.

**Checkpoint**: The kext source matches its contract, and the workflow can check a build.

---

## Phase 3: User Story 1 - Switch the limit from the command line (Priority: P1) 🎯 MVP

**Goal**: `sudo chargelimit set 80` or `set 100` changes the limit and reports success only when it is verified.

**Independent Test**: In the build, the `set` cases return the contract's exit codes. On the laptop, quickstart.md sections 4 and 5 pass using `./chargelimit` without installing it.

- [X] T006 [US1] In `tools/charge-limit/cli/chargelimit.c`, accept a `set` value only if the argument is exactly the text `80` or `100` (G4). `080`, `+80` and `" 80"` exit 2 and name the two allowed values. Keep the check order in contracts/cli.md: value (2), root (4), kext (3), operation (1).
- [X] T007 [US1] Add the `set` cases from contracts/build-artifact.md to `tools/charge-limit/tests/cli.sh`: `set`, `set 79`, `85`, `101`, `abc`, `080`, `+80` exit 2; `set 80` without root exits 4; `sudo ... set 80` exits 3. Depends on T004, T006.
- [X] T008 [P] [US1] Create `tools/charge-limit/tests/rootcheck.c`, the kext-level check in quickstart.md section 4 that bypasses the command. Without root it sends `SetChargeLimit`=100 and `Refresh`, and expects `kIOReturnNotPrivileged` for both. With root it sends only `SetChargeLimit`=79 and expects `kIOReturnBadArgument`, so it never sends an accepted value as root. Exit 0 if all match, 1 if not, 3 if the kext is not running.
- [X] T009 [US1] Add a `rootcheck` target to `tools/charge-limit/Makefile` (same flags as the CLI, output `build/rootcheck`), and build and upload it in `.github/workflows/charge-limit.yml` as a tar in a separate artifact `charge-limit-tests`. The laptop has no compiler, and the contents of `charge-limit` must stay as contracted. Add its SHA-256 to `BUILD-INFO.txt`. Depends on T005, T008.

**Checkpoint**: US1 source is complete. For an MVP-only delivery, go to Phase 7 now.

---

## Phase 4: User Story 2 - See the current limit (Priority: P2)

**Goal**: `chargelimit get [--json]` shows 80, 100 or unknown, and says whether the value is fresh.

**Independent Test**: In the build, `get` without the kext exits 3 with empty stdout. On the laptop, quickstart.md section 3 steps 2 and 5 pass.

- [X] T010 [US2] In `get()` in `tools/charge-limit/cli/chargelimit.c`, produce the output in contracts/cli.md (G3): JSON `null` for unknown, text `limit: unknown`, and the last-known suffix on every reading that is not fresh, unknown included. Definitions: `data-model.md` `Limit reading.limit`, `data-model.md` `Limit reading.raw`, `data-model.md` `Limit reading.fresh`. Depends on T006 (same file).
- [X] T011 [US2] Add to `tools/charge-limit/tests/cli.sh`: `get` and `get --json` exit 3 with empty stdout, with and without root; `get --bad` exits 2. Depends on T007, T010.

**Checkpoint**: The read interface for the later app matches its contract.

---

## Phase 5: User Story 3 - The limit survives a restart (Priority: P3)

**Goal**: The last verified choice is applied at each macOS start.

**Independent Test**: In the build, the `apply` cases return the contract's exit codes. On the laptop, quickstart.md section 6 passes.

- [X] T012 [US3] In `tools/charge-limit/cli/chargelimit.c`, make saving atomic and reading strict (G5, research.md R5). Definitions: `data-model.md` `Saved choice.Path`, `data-model.md` `Saved choice.Content`, `data-model.md` `Saved choice.Owner, mode`, `data-model.md` `Saved choice.Write`. Read the whole file, so extra lines or NUL bytes count as damaged. Set owner and mode explicitly, not through umask. Remove the temporary file on any error. Delete the old `strtol` parser. Print the success line of `set` only after saving; if saving fails, exit 1 and say that the limit is active but not saved. Depends on T010 (same file).
- [X] T013 [P] [US3] In `tools/charge-limit/cli/io.github.baobaoit.chargelimit.plist`, change the program to `/Library/PrivilegedHelperTools/io.github.baobaoit.chargelimit` with argument `apply` (G6, research.md R6).
- [X] T014 [US3] Create `tools/charge-limit/install.sh` (POSIX sh) with `install`: require root (exit 4) and a known argument (exit 2); take `chargelimit` and the plist from the script's own directory; create the files, link, owners and modes under "Installed files" in contracts/build-artifact.md; unload an old job if there is one, then `launchctl bootstrap system`. Create missing parent folders without changing existing ones. Never touch the saved choice, and use no developer tools. Depends on T013.
- [X] T015 [US3] Add the four `apply` rows from contracts/build-artifact.md to `tools/charge-limit/tests/cli.sh`: no saved choice exits 0; empty, `85`, and `80` plus extra text exit 1; `80` exits 3 after the 30 s wait. Remove the test's saved choice on every exit path with `trap`. Depends on T011, T012.

**Checkpoint**: Damaged choices are refused, and the root job runs only a root-owned file.

---

## Phase 6: User Story 4 - Install and remove safely (Priority: P3)

**Goal**: The owner can install from the build result and remove everything, with the limit set to 100 first.

**Independent Test**: The build result holds every file in contracts/build-artifact.md. On the laptop, quickstart.md section 7 passes.

- [X] T016 [US4] Add `uninstall [--force]` to `tools/charge-limit/install.sh` (G7, research.md R7): run the installed program with `set 100` first; if that fails, stop with its exit code, remove nothing, and mention `--force`. With `--force`, skip that step and warn that the battery controller may keep its last limit. Then unload the job and remove the installed files and the saved choice. Already-missing files are not an error. Depends on T014.
- [X] T017 [US4] In `tools/charge-limit/Makefile`, copy `install.sh` and the daemon plist into `build/` as part of `all`, and make `install` and `uninstall` only call `sudo sh build/install.sh`. Remove the old inline steps. Depends on T009, T016.
- [X] T018 [US4] In `.github/workflows/charge-limit.yml`, run `sh -n` on `install.sh` and pack all six items in contracts/build-artifact.md. Fail the build if one is missing from the tar. Depends on T009, T017.
- [X] T019 [P] [US4] Update `tools/charge-limit/README.md` (G9): kernel range 25.0.0-25.99.99 and the other keys by link to contracts/efi-entries.md; install and removal with `install.sh`; JSON `null` for unknown; the root-owned program path; test order by link to quickstart.md. Delete the replaced text.

**Checkpoint**: All source work (G1-G9) is finished.

---

## Phase 7: Delivery - remote build and EFI

**Purpose**: Get a checked kext into the repo EFI (FR-012, FR-013, FR-015, FR-016).

- [X] T020 Review the full diff of `tools/charge-limit/` and `.github/workflows/charge-limit.yml` against G1-G9 in research.md R11 and the four contracts. Compile the kext and CLI sources in Windows if the earlier cross-compiler is still available; otherwise say that this was skipped. Test the CLI against a mock kext, kept in `$TMP`: an unknown setting gives `null` or `limit: unknown`; a reading without root is marked as last known; a failed `set` and a failed save each exit 1 and keep the old saved choice. If a case cannot be run, name it and leave T020 open.
- [X] T021 First update `knowledge/battery-charge-limit.md`: status "G1-G9 fixed in source; not built on macOS or booted; EFI unchanged", and delete the resolved G1-G9 item from `## Open` (FR-017). Commit `tools/charge-limit/`, `.github/workflows/charge-limit.yml`, `specs/003-charge-limit-cli/`, `AGENTS.md` and `knowledge/battery-charge-limit.md`. Then scan every commit in `origin/main..HEAD` for the four real SMBIOS values in the local `EFI/OC/config.plist`, printing only match counts. All must be 0 (SC-008).
- [X] T022 Tell the owner that the push makes the source in `tools/charge-limit/` public, then run `git push -u origin 003-charge-limit-cli`. If `.github/workflows/charge-limit.yml` fails, read the log, fix the cause, and repeat T021-T022. If `ld -kext` cannot link on the runner, use the fallback in plan.md "Risks".
- [X] T023 Download both artifacts into the git-ignored `tools/charge-limit/build/` and make every check in research.md R9 and quickstart.md section 1: run succeeded, run commit equals the pushed commit, hashes match `BUILD-INFO.txt`, 64-bit x86 kext bundle, expected ID and version in `Info.plist`. Note the run ID and commit for T029. Read the output of the `kmutil libraries` step and stop if it lists unresolved symbols; if the tool itself failed on the runner, note that for T032. Fallback build in macOS: build from a clean checkout of the pushed commit, run `tests/cli.sh`, and write the commit and SHA-256 values to `BUILD-INFO.txt`. Then make the same checks, except those about the run.
- [X] T024 [P] Compile `tools/charge-limit/acpi/SSDT-CHGLIMIT.dsl` with `SSDTTime/Scripts/iasl.exe` (0 errors, 0 warnings) and copy the result to `EFI/OC/ACPI/SSDT-CHGLIMIT.aml`.
- [X] T025 Copy the checked `BBAsusChargeLimit.kext` to `EFI/OC/Kexts/BBAsusChargeLimit.kext` and confirm that both files match the download by SHA-256. Depends on T023.
- [X] T026 [P] Write `$TMP/edit_config.py <in.plist> <out.plist>`, which inserts the two entries of contracts/efi-entries.md at the positions given there. Edit as text, keeping tabs and line endings; do not re-serialize with plistlib. Fail if an entry already exists or an anchor is not found exactly once. Then parse input and output with plistlib and confirm that the two entries are the only difference.
- [X] T027 Back up the local `EFI/OC/config.plist` to `$TMP`, run the script on it, and replace it only if `ocvalidate` 1.0.8 exits 0 on the output. Depends on T024, T025, T026.
- [X] T028 Run the same script on `git show HEAD:EFI/OC/config.plist`, check it with `ocvalidate`, and stage it with the `--cacheinfo` procedure in `knowledge/opencore-efi.md`. Confirm that the staged and local configs differ only in the four SMBIOS secrets, no real value is staged, and all invariants in contracts/efi-entries.md hold, including that every entry exists on disk and nothing on disk is unlisted. Restore skip-worktree and confirm `S`. Depends on T027.
- [X] T029 Update `knowledge/battery-charge-limit.md` (status, build run and commit), `knowledge/kexts.md`, `knowledge/acpi-ssdts.md` and `knowledge/opencore-efi.md` to the new counts and entries. Delete replaced facts and keep hardware claims `[?]`. `knowledge/kexts.md` is already 53 bytes over its 8 KB budget, so trim it too. `python scripts/kb_lint.py` exits 0. Depends on T028.
- [X] T030 Stage `EFI/OC/ACPI/SSDT-CHGLIMIT.aml`, `EFI/OC/Kexts/BBAsusChargeLimit.kext/` and the four topics. Commit with the staged config using plain `git commit` (no `-a`, no paths, because either could commit the real config). Repeat the T021 secret scan before pushing, confirm `S` again, and delete the config backup in `$TMP`. Depends on T029.

**Checkpoint**: The repo EFI is ready for the USB disk.

---

## Phase 8: Hardware acceptance (USB boot disk)

**Purpose**: Prove the success criteria. Follow `specs/003-charge-limit-cli/quickstart.md`, and report raw output, not only pass or fail.

### T039, switch to the renamed build

State on 2026-12-22: the old version is uninstalled (limit left at 100). The USB EFI has `BBAsusChargeLimit.kext`, from GitHub run 51085315545, commit `c732223`; hash, `ocvalidate` and SMBIOS checked. It booted on 2026-12-22 21:50. The internal EFI is unchanged. The new macOS files are in `~/charge-limit-new`. Only names changed; the function is the same.

- [X] T039 OWNER (second restart SKIPPED): start the renamed build and install it.
  - [X] Uninstall the old version, back up the USB EFI to `~/OC-backups/EFI-usb-2026-12-22-pre-rename` (real SMBIOS, never commit), update the USB EFI
  - [X] Restart from the USB disk. If macOS does not start, start from the internal disk and restore that backup to the USB
  - [X] Install, set 80 and check:
    ```sh
    kmutil showloaded | grep -i chargelimit      # io.github.baobaoit.BBAsusChargeLimit
    sudo sh ~/charge-limit-new/install.sh install
    sudo chargelimit set 80
    sudo chargelimit get                         # limit: 80%, EC: 50805050
    ```
  - [ ] Restart from the USB disk again, then only `sudo chargelimit get`: still 80 % (the start-up job works; this also counts as restart 1 of T035)
  - [X] Agent: record the results here and in `knowledge/battery-charge-limit.md`, `knowledge/kexts.md` and `knowledge/opencore-efi.md` ("not booted yet" notes), run `python3 scripts/kb_lint.py`, then ask the owner about commit, push and a pull request to `main`
  - Result: 2026-12-22 21:50 start: `io.github.baobaoit.BBAsusChargeLimit (1.0.0)` loaded, no new panic report. Before installing, `EC: 64005f64`: the 100 % limit was still there after the restart, with no start-up job. Install: no errors. `set 80`: `limit set to 80% (EC verified, saved)`, then `limit: 80%`, `EC: 50805050`. The start-up job is registered (last exit code 0). Second restart: SKIPPED by the owner 2026-12-22, not tested.

### First test session (2026-12-22, old names)

State on 2026-12-22: the USB disk has the new EFI, checked by hash. The macOS files are in the folder `charge-limit` on its OPENCORE partition. The first start from USB worked the same day; T032 and T033 passed. The owner then skipped the rest of T034-T036; they stay open below in case of problems.

1. Start macOS **from the USB disk**. If it does not start, start from the unchanged internal disk; the old USB EFI is in the Windows backup named in `knowledge/opencore-efi.md`.
2. The tests need only the USB files, not this repo. To record results in macOS, use branch `003-charge-limit-cli` and pull. If git says `EFI/OC/config.plist` would be overwritten, do not discard it, because it may hold real SMBIOS values: `git update-index --no-skip-worktree EFI/OC/config.plist`, `git stash`, pull, `git stash pop`, `git update-index --skip-worktree EFI/OC/config.plist`.
3. Do T032 first, then T033-T036. Full steps and expected results are in `specs/003-charge-limit-cli/quickstart.md`; the boxes below only track progress.
4. Put raw output under "Result". Never add serial, MLB, ROM or UUID.

- [X] T031 OWNER: Back up the USB EFI, then copy the repo EFI to the **USB** disk with "Copy to USB" in `knowledge/opencore-efi.md`. Copy both unpacked build results too. An agent may prepare and hash-check the staging copy.
- [X] T032 OWNER: US1, US2 - `specs/003-charge-limit-cli/quickstart.md` section 3, first start. Write down the raw value from step 2 **before** any `set`. If a `set` is reported as not kept, stop and use research.md R4; a kext change means repeating T020-T023, T025 and T029-T031. The EFI entries are already in both configs, so repeat T026-T028 only if an entry itself changes.
  - [X] Copy the files (mount the USB's OPENCORE partition first if it is missing). Step 0 of section 3 is not needed, because `kmutil libraries` passed on the runner.
    ```sh
    cp -R /Volumes/OPENCORE/charge-limit ~/ && cd ~/charge-limit && chmod +x chargelimit rootcheck
    ```
  - [X] `kmutil showloaded | grep -i chargelimit` lists the kext
  - [X] `sudo ./chargelimit get`: note the `EC:` value **before any `set`**
  - [X] `sudo sh install.sh install`: no errors
  - [X] `time sudo chargelimit set 80`, then `time sudo chargelimit set 100`: both "EC verified, saved", each under 5 s
  - [X] `chargelimit get`, then `chargelimit get --json`: 100, marked as last known
  - **Stop** if a `set` says the EC did not keep the value: run `sudo chargelimit get`, record `EC:`, and do not go on.
  - Result (first `EC:` value, times, output): 2026-12-22, started from USB, kext 1.0.0 loaded, hashes match `BUILD-INFO.txt`. Before any `set`: `limit: unknown`, `EC: 50805f64` (same cached at kext load and re-read with sudo). Install: no errors. `set 80`: `limit set to 80% (EC verified, saved)`, 0.065 s, then `EC: 50805050`. `set 100`: `limit set to 100% (EC verified, saved)`, 0.082 s. `get`: `limit: 100% (last known; use sudo to re-read)`, `EC: 64005f64`; JSON `{"limit":100,"raw":"64005f64","fresh":false}`.
- [X] T033 OWNER: US1 - `specs/003-charge-limit-cli/quickstart.md` section 4, refused input (SC-005). Run `./rootcheck` without sudo, then with sudo: both exit 0, and the limit and saved choice are unchanged.
  - [X] `sudo chargelimit set 80`, then `sudo chargelimit set` with `79`, `85`, `101`, `abc` and `080`; `echo $?` after each shows 2
  - [X] `chargelimit set 100` without sudo: exit 4
  - [X] In `~/charge-limit`: `./rootcheck; echo $?`, then `sudo ./rootcheck; echo $?`: both 0
  - [X] `sudo chargelimit get` and `cat /Library/Preferences/io.github.baobaoit.chargelimit` still say 80
  - Result: 2026-12-22, all as expected. `79`, `85`, `101`, `abc`, `080`: "the limit must be 80 or 100", exit 2. `set 100` without sudo: exit 4. `rootcheck` without sudo: both requests `0xe00002c1`, exit 0; with sudo: 79 gives `0xe00002c2`, exit 0. Afterwards `limit: 80%`, `EC: 50805050`, saved choice `80`.
- [ ] T034 OWNER (rest SKIPPED, not passed): US1 - `specs/003-charge-limit-cli/quickstart.md` section 5, charging (SC-001, SC-002). If charging does not stop near 80 %, the feature is not finished; use plan.md "Risks".
  - [X] Battery below 78 %, `sudo chargelimit set 80`, connect AC power; `pmset -g batt` shows that charging stops near 80 %
  - [ ] Stays between 78 % and 82 % for 2 hours
  - [ ] `sudo chargelimit set 100`: charges past 82 % and reaches at least 99 %
  - Result (times and percentages): 2026-12-22, 80 set, AC connected about 21:05 at 70 %. `pmset` showed 83 % charging at 21:15:54 and 84 % "not charging" from 21:16:54. Battery's own values while stopped: 2234/2806 mAh = 79.6 %, 0 mA. SC-001 uses real charge (owner's decision). It held at exactly 79.6 % for 18 minutes (to 21:35), then the owner ended the test: the 2-hour hold and the 100 % charge are SKIPPED, not passed.
- [ ] T035 OWNER (SKIPPED, not passed): US3 - `specs/003-charge-limit-cli/quickstart.md` section 6, 3 restarts, 2 power-offs, the 100 % restart, the Windows change (started from the BIOS boot menu) and the damaged choice (SC-004, SC-006).
  - After each start: `sudo chargelimit get` within 1 minute of login, and no new panic report.
  - [ ] 80 set: restart 1
  - [ ] 80 set: restart 2
  - [ ] 80 set: restart 3
  - [ ] 80 set: full power-off 1
  - [ ] 80 set: full power-off 2
  - [ ] 100 set: restart, still 100
  - [ ] 80 set in macOS, 100 set with MyASUS in Windows (started from the BIOS boot menu), then macOS shows 80
  - [ ] Damaged choice: `echo 85 | sudo tee /Library/Preferences/io.github.baobaoit.chargelimit`, restart; `sudo launchctl print system/io.github.baobaoit.chargelimit` shows last exit code 1 and the limit is unchanged; then set 80 again
  - Result (`EC:` value after each start): SKIPPED by the owner 2026-12-22, not tested.
- [ ] T036 OWNER (SKIPPED, not passed): US4 - `specs/003-charge-limit-cli/quickstart.md` section 7, way back through the internal disk, removal and reinstall (SC-007).
  - [ ] Start from the internal disk: macOS works as before, `chargelimit get` exits 3
  - [ ] Start from USB, in `~/charge-limit`: `sudo sh install.sh uninstall` sets 100 first and removes the files
  - [ ] On the **USB** config only, set the `SSDT-CHGLIMIT.aml` and `BBAsusChargeLimit.kext` entries to `Enabled=false` and restart: kext not listed, no `chargelimit` job, battery reaches at least 99 %
  - [ ] To keep the feature: turn both entries on, restart, `sudo sh install.sh install`, `sudo chargelimit set 80`
  - Result: SKIPPED by the owner 2026-12-22, not tested.

---

## Phase 9: Polish

- [X] T037 Record the results in `knowledge/battery-charge-limit.md` as `[V date how]` facts: raw value left by MyASUS, whether the limit survives a restart and a power-off, time per change, charging behaviour. Resolve its `## Open` items, and update `knowledge/kexts.md`, `knowledge/acpi-ssdts.md` and `knowledge/opencore-efi.md`. `python scripts/kb_lint.py` exits 0 (FR-017).
- [X] T038 Set the status in `specs/003-charge-limit-cli/spec.md` to complete only if SC-001 to SC-008 all passed; otherwise list what is missing there. Repeat the secret scan, then commit.
  - Closed 2026-12-22 by the owner's decision, although not every criterion passed; the skipped tests are listed in the spec status.
  - Do T037 and T038 only after T032-T036 have results. The secret scan needs the real SMBIOS values from a local `EFI/OC/config.plist`; if the macOS copy holds placeholders, do the scan in Windows before pushing.

---

## Dependencies & Execution Order

```text
Phase 1 -> Phase 2 -> US1 (P1) -> US2 (P2) -> US3 (P3) -> US4 (P3) -> Phase 7 -> Phase 8 -> Phase 9
                        \________ MVP only ________________________/
```

- **US1**: needs only Phase 2.
- **US2 and US3**: independent of the other stories in behaviour, but they edit the same `chargelimit.c` and `tests/cli.sh`, so do them in order.
- **US4**: extends the `install.sh` from US3.
- **Phase 7**: T021-T023 and T025 are strictly in order. T024 and T026 can be done at any time.
- **Phase 8**: T031 and T032 first. T034 can overlap other work, but not a `set` or a restart. T036 last.

## Parallel Examples

- **Phase 2**: T002 (`BBAsusChargeLimit.cpp`) with T004 (`tests/cli.sh`).
- **US1**: T006 (`chargelimit.c`) with T008 (`tests/rootcheck.c`).
- **US2**: none; both tasks depend on earlier edits to the same files.
- **US3**: T012 (`chargelimit.c`) with T013 (daemon plist).
- **US4**: T016 (`install.sh`) with T019 (`README.md`).
- **Phase 7**: T024 (SSDT) and T026 (edit script) while the remote build runs.

## Implementation Strategy

**Recommended (as in the plan)**: Finish Phases 1-6 in Windows, then push once, update the EFI once, and test in one session.

**MVP first**: Phases 1-3, then Phase 7, then T031-T034 without the `install.sh` steps. This gives a working `sudo ./chargelimit set 80`, which must be repeated after a restart if the controller does not keep it. In this case the contract's full file list (T018) does not apply yet, and US2-US4 need another push and download. They do not change the kext, so the EFI stays as it is.

**Stop points**: a failed baseline (T001), any secret match (T021, T030), a failed download check (T023), and an unverified `set` on the laptop (T032).
