---

description: "Task list for P-core and E-core awareness with IntelHybridCores"
---

# Tasks: P-core and E-core awareness in macOS

**Input**: Design documents from `specs/004-intel-hybrid-cores/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/, quickstart.md

**Tests**: The spec asks for measurements on the laptop, not for a test suite. `hctest.sh` is the measuring tool and part of the feature. It is checked in Windows against fake commands in `$TMP`, because its first real run is the comparison value.

**Organization**: Phases 3-6 hold each story's preparation. The commit, the USB update and the hardware tests serve all stories at once, so they are Phases 7-8: one USB update, one test session.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependency on an unfinished task)
- **[Story]**: The user story the task belongs to (US1-US4)
- Paths are repo-relative. `$TMP` is the session scratchpad; never put scratch files in the repo.
- **OWNER**: done by the owner on the laptop. An agent must not mark it done without the owner's result.

**Safety rules for every task**

- `EFI/OC/config.plist` is skip-worktree and holds real SMBIOS values. Never `git add` it or print its `PlatformInfo` values.
- Stage files by name, never with `git add -A`.
- Do not use the `baobaoit` EFI or `USB.OC.EFI-BACKUP` as a reference.
- Do not change the internal disk's EFI. It is the fallback and the comparison setup. Both disks start the same macOS on the internal SSD.
- Do not change the USB disk's EFI before T006 has a result.
- End commit messages with `Co-Authored-By: Claude <noreply@anthropic.com>`. Push only when the owner asks.

---

## Continue here (macOS)

**State 2026-12-23**: T001-T005 and T007-T020 are done. `hctest.sh` was on the USB root for the tests; it is no longer there. T021 is done too, before T006 (owner decision, 2026-12-23): the USB EFI has IntelHybridCores, the internal EFI is unchanged. T006 can still be measured from the internal EFI. T022 and T024 passed. T006 is measured; T023 failed SC-004 (+97 %), which blocks the feature. The owner chose to roll back and wait for a newer upstream release. USB, local and committed config are rolled back; next: start from USB and confirm `feature: not loaded` (T029). T025-T028 are not run. **Closed as blocked by the owner on 2026-12-23**; only the USB start check is open.

T005 and T021 were written for Windows. In macOS, use the steps below instead; the task's checks still apply. Tick the task and fill in its "Result" line here.

**1. Get the repo** (needs `git` and `python3`; `xcode-select --install` provides both). Use a fresh clone, because an older one can hold a hidden `config.plist` with real SMBIOS values that blocks a pull:

```sh
git clone -b 004-intel-hybrid-cores https://github.com/baobaoit/ASUS-ExpertBook-i5-1235U-Hackintosh.git ~/oc-spec004
cd ~/oc-spec004
```

This clone has only placeholder SMBIOS values, so the skip-worktree steps do not apply to it. Never copy the USB `config.plist` into it.

**2. T005 - script to USB (done; run the commands again only if `hctest.sh` changes).** Start macOS from the **internal** disk and connect the USB disk. If it does not start, stop: there is no fallback. If `/Volumes/OPENCORE` is missing, find the partition with `diskutil list` and run `sudo diskutil mount <diskXsY>`.

```sh
cp -X tools/hybrid-cores/hctest.sh /Volumes/OPENCORE/
shasum -a 256 tools/hybrid-cores/hctest.sh /Volumes/OPENCORE/hctest.sh   # both 29234890fb1a567cc20b3908ec4c6f92355275bb3d6f6bfe2657abafec2523a9
```

**3. T006 - comparison value.** Still on the internal disk's EFI, on the charger, other apps closed:

- [ ] System Settings > General > Software Update: automatic installation of macOS updates is off
- [ ] Note the CPU name in About This Mac
- [ ] `cd /Volumes/OPENCORE; sh hctest.sh info` prints `feature: not loaded`
- [ ] `sh hctest.sh speed` (about 3 minutes): note the 3 times and the median. `TOO SHORT` means: raise `LOOPS`, commit, and repeat steps 2 and 3

T023 needs this median. After step 4 it can only be measured from the internal EFI, as long as that keeps the old setup.

**4. T021 - USB EFI.** Run it as one block from the clone. It stops at the first error and replaces the USB config only after `ocvalidate` passes.

```sh
cd ~/oc-spec004
curl -L --create-dirs -o /tmp/oc108/oc.zip https://github.com/acidanthera/OpenCorePkg/releases/download/1.0.8/OpenCore-1.0.8-RELEASE.zip
unzip -q -o /tmp/oc108/oc.zip -d /tmp/oc108
(
set -e
V=/Volumes/OPENCORE; C=$V/EFI/OC/config.plist
B=~/OC-backups/EFI-usb-$(date +%F)-pre-hybridcores        # real SMBIOS, never commit
test ! -e "$B"; mkdir -p "$B"; cp -RX $V/EFI "$B/"; diff -r $V/EFI "$B/EFI"
python3 tools/hybrid-cores/edit_config.py $C "$B/config.new.plist"
/tmp/oc108/Utilities/ocvalidate/ocvalidate "$B/config.new.plist"
cp -RX EFI/OC/Kexts/IntelHybridCores.kext $V/EFI/OC/Kexts/
diff -r EFI/OC/Kexts/IntelHybridCores.kext $V/EFI/OC/Kexts/IntelHybridCores.kext
cp -X tools/hybrid-cores/hcoff.nsh $V/
cmp tools/hybrid-cores/hcoff.nsh $V/hcoff.nsh; cmp tools/hybrid-cores/hctest.sh $V/hctest.sh
cp -X "$B/config.new.plist" $C; cmp "$B/config.new.plist" $C
rm "$B/config.new.plist"
echo "USB ready"
)
```

`edit_config.py` fails if anything but the two entries would change, so the SMBIOS values stay as they are. Without `USB ready`, do not start from USB: read the error first. Then eject the USB disk in Finder or with `diskutil eject`.

**5. T022-T028 - tests from USB.** Start from the USB disk and follow Phase 8 below in order. The median from step 3 is the argument for `speed` in T023.

**6. T029-T031 - record and commit.** Update `knowledge/cpu-cores.md`, `knowledge/kexts.md` and `knowledge/opencore-efi.md`, then run `python3 scripts/kb_lint.py`. Stage files by name, and check for secrets before each commit and push (all counts 0):

```sh
python3 tools/hybrid-cores/check_secrets.py /Volumes/OPENCORE/EFI/OC/config.plist --staged
python3 tools/hybrid-cores/check_secrets.py /Volumes/OPENCORE/EFI/OC/config.plist origin/main..HEAD
```

If a result blocks the feature, the rollback of the committed config (T029) can also be done in this clone. The local config on the Windows side then needs the same rollback.

---

## Phase 1: Setup

**Purpose**: Confirm the starting point.

- [X] T001 Confirm the baseline and save it to `$TMP/baseline.txt`: branch is `004-intel-hybrid-cores`; `git ls-files -v EFI/OC/config.plist` shows `S`; `OpenCore-1.0.8-RELEASE/Utilities/ocvalidate/ocvalidate.exe EFI/OC/config.plist` exits 0; the counts equal the "before" numbers in contracts/efi-entries.md; `Kernel > Add` index 11 (from 0) is `CpuTopologyRebuild.kext`, enabled; note the `boot-args` text for T014. Stop and report if any differ.

---

## Phase 2: Foundational (blocks the USB update)

**Purpose**: The measuring script and the comparison value. The value must be measured with the current CPU setup, so it cannot be recovered later without a rollback.

- [X] T002 Create `tools/hybrid-cores/hctest.sh` (POSIX sh, LF line endings) with the command check, the exit codes and `info` from contracts/test-script.md.
  - Counts: `hw.perflevel0.*` and `hw.perflevel1.*` (`physicalcpu`, `logicalcpu`), `hw.physicalcpu`, `hw.logicalcpu`. Expected values: `data-model.md` `Core map.Performance`, `data-model.md` `Core map.Efficiency`. Judge the number of bits in the masks, not their exact values.
  - Activation: `debug.hc_stat`, `debug.hc_selftest`, `debug.hc_log`. Meaning of each value: `data-model.md` `Activation state.State`. Print the action text for a state other than 1, and exit 1.
  - No `debug.hc_stat`: print `feature: not loaded` and exit 0.
  - Print no serial number, UUID or host name.
- [X] T003 Add `speed [seconds]` to `tools/hybrid-cores/hctest.sh` per contracts/test-script.md. Depends on T002 (same file).
  - Check AC power with `pmset -g batt` first. Then check for an idle laptop with `top -l 2 -s 5 -n 0`, which also works without the kext. Use only the last `CPU usage` line, because the first one is not a 5 s sample: busy CPUs = (100 - idle %) / 100 x `hw.logicalcpu`. Exit 3 above 0.5, or if there is no idle value.
  - Time the loop with `command time -p`, not `/usr/bin/time`: it finds `time` through `PATH`, so T004 can replace it.
  - Start loads with `taskpolicy -c background yes >/dev/null &`, keep their process IDs, and stop them on normal end, error, Ctrl-C and TERM with `trap`. Stop only those IDs, never by name.
  - Limit for the difference: `data-model.md` `Results.Time against current setup, SC-004`.
  - Rest 60 s only between runs, not after the last one: it cannot change a result, and it makes the test a minute shorter. Correct that sentence in `specs/004-intel-hybrid-cores/contracts/test-script.md` in the same edit.
  - Choose the loop count for about 12 s per run. The contract's 10 s minimum is confirmed in T006.
- [X] T004 Check `info` and `speed` of `tools/hybrid-cores/hctest.sh` in Windows: `sh -n`, no CR characters, then runs against fake `sysctl`, `pmset`, `taskpolicy`, `sw_vers`, `sleep`, `top` and `time` in `$TMP/mock/`, first in `PATH`. With the fake `sleep` and a short loop each case takes seconds; give each case its own folder and run them at the same time. Cases: kext not loaded (0); state 1 with correct counts (0); states 0 and 2-7 (1); selftest `FAIL` (1); wrong core counts (1); wrong command (2); on battery (3); busy laptop, from the last `top` sample only (3); no idle value (3); speed at +5 % (0) and just above it (1); no load left running after a normal end and after an interrupt. Depends on T003.
- [X] T005 (macOS: use "Continue here", step 2) Copy `tools/hybrid-cores/hctest.sh` to the root of the USB partition `OPENCORE` and confirm that it has no CR characters and the same SHA-256 as the repo file (`core.autocrlf=true` can change it). Do not touch `EFI/` on the USB. If the USB disk is not connected, ask the owner to connect it. Depends on T004.
- [ ] T006 OWNER: `specs/004-intel-hybrid-cores/quickstart.md` section 1, started from the **internal** disk, on the charger, other apps closed. `speed` takes about 3 minutes.
  - [X] macOS starts from the internal disk. If not, **stop**: there is no fallback. Fix that first and record it in `knowledge/opencore-efi.md`
  - [ ] Automatic installation of macOS updates is off (FR-015)
  - [X] `sh hctest.sh info` prints `feature: not loaded`; note the CPU name there and the one in About This Mac
  - [X] `sh hctest.sh speed`: note the 3 times and the median. If a run is under 10 s, raise the loop count, repeat T004 and T005, and measure again. If T020 is already done, commit the changed script before T021
  - Result (macOS build, CPU name, 3 times, median, SHA-256 of `hctest.sh`): 2026-12-23, internal EFI, 26.7.4 (25G429), `12th Gen Intel(R) Core(TM) i5-1235U`; 20.78 / 20.26 / 19.92 s, **median 20.26 s**; script `29234890...2523a9`. Automatic updates off: owner to confirm.

**Checkpoint**: Fallback proven and comparison value recorded. From here the loop count and the `speed` code must not change; a change makes this value invalid.

---

## Phase 3: User Story 1 - macOS knows the two core types and uses them (Priority: P1) 🎯 MVP

**Goal**: The repo EFI loads IntelHybridCores instead of CpuTopologyRebuild, and the script can measure placement.

**Independent Test**: In Windows, both configs pass `ocvalidate` and all invariants in contracts/efi-entries.md. On the laptop, T022-T024 pass.

- [X] T007 [US1] Add `place` to `tools/hybrid-cores/hctest.sh` per contracts/test-script.md, with the share formulas in research.md R7. Limits: `data-model.md` `Results.E share, SC-002`, `data-model.md` `Results.P share, SC-003`. Depends on T003 (same file). Do not touch the `speed` code or its loop count.
  - Start a sample with `sysctl debug.hc_stat=20`. Read it only when the text no longer contains `occ running`, and exit 3 if there is no ` | occ ` part.
  - The sample part looks like this (upstream `src/IntelHybridCores.cpp`, `statSysctl`): ` | occ 1987 smp: P 1.02/2 (HT pair 0.03) E 3.91/8, E idle while HT pair busy 2%`. Read `P`, `HT pair` and `E` only from this part: `P 0x…`, `E 0x…`, `bg E/P` and `fg P/E` appear earlier in the same line.
  - Do the arithmetic with `awk`, and treat a sum of 0 as "cannot measure" (3).
- [X] T008 [US1] Check `place` of `tools/hybrid-cores/hctest.sh` with the fake commands from T004, in parallel again: E share 70 %, 69 % and 50 %; P share 80 %, 79 % and 50 % (0; 0 with `BELOW TARGET`; 1); idle sample above 0.5 CPUs (3); state other than 1 (3); sample still running at the first read; missing sample part (3). Repeat the T004 cases once. Depends on T004, T007.
- [X] T009 [P] [US1] Download the release with the `gh` command in quickstart.md section 2 into a new empty folder in `$TMP`. Check the zip before unpacking it: `data-model.md` `Component decision.Release SHA-256`. Then check that `Info.plist` has the version in `data-model.md` `Component decision.Version` and that the program is x86_64. Copy only `IntelHybridCores.kext`, unchanged, to `EFI/OC/Kexts/IntelHybridCores.kext/`, and confirm by hash that every file matches (FR-003). Stop on any mismatch.
- [X] T010 [P] [US1] Write `$TMP/edit_config.py <in.plist> <out.plist>`, which makes the two changes in contracts/efi-entries.md. Edit as text and keep tabs and the input's line endings: the local config has CRLF, the one from `git show HEAD:` has LF. Do not re-serialize with plistlib. Test the script on both forms. Fail if `IntelHybridCores.kext` already exists or an anchor is not found exactly once. Then parse both files with plistlib and confirm that those two entries are the only difference.
- [X] T011 [US1] Back up the local `EFI/OC/config.plist` to `$TMP` without printing it, run the script on it, and replace it only if `ocvalidate` 1.0.8 exits 0 on the output (FR-013). Depends on T009, T010.
- [X] T012 [US1] Run the same script on `git show HEAD:EFI/OC/config.plist`, check it with `ocvalidate`, and stage it with the `--cacheinfo` procedure in `knowledge/opencore-efi.md`. Then restore skip-worktree and confirm `S`. Confirm every invariant in contracts/efi-entries.md, including that every entry exists on disk and nothing on disk is unlisted, that `boot-args` is unchanged (FR-008), and that the staged (LF) and local (CRLF) configs, compared as parsed plists, differ only in the four SMBIOS secrets. Depends on T011.

**Checkpoint**: The EFI change is ready but not committed. It is not active on any disk yet.

---

## Phase 4: User Story 2 - Use a trusted component, develop only if needed (Priority: P2)

**Goal**: The choice, its evidence and what is still unproven are recorded in one place.

**Independent Test**: From `knowledge/cpu-cores.md` and its link to research.md R9, a reader can name the source, version and reason, see every fork and what it adds, and tell verified facts from expectations.

- [X] T013 [US2] Create `knowledge/cpu-cores.md` from `templates/note.md` with the component decision (FR-001, FR-002, FR-009). Fields: `data-model.md` `Component decision.Source`, `data-model.md` `Component decision.Version`, `data-model.md` `Component decision.Release SHA-256`, `data-model.md` `Component decision.Unproven`.
  - Decisions: why the original; one line for the forks with a link to research.md R9; why CpuTopologyRebuild is off; when a fork would make sense.
  - Tag upstream reports `[R]` and everything about this laptop `[?]`.
  - Add an empty results table with one row for each of these: `data-model.md` `Test record.macOS`, `data-model.md` `Test record.Activation`, `data-model.md` `Test record.Core counts`, `data-model.md` `Test record.Placement`, `data-model.md` `Test record.Speed`, `data-model.md` `Test record.Starts`. Enter the comparison value from T006 when it exists.

**Checkpoint**: The decision can be reviewed before anything is started with the kext.

---

## Phase 5: User Story 3 - Try it safely and go back (Priority: P2)

**Goal**: The owner has a one-start off switch and written rollback steps before the first start.

**Independent Test**: The text in `hcoff.nsh` equals the config's `boot-args` plus ` -hcoff`. On the laptop, T025-T027 pass.

- [X] T014 [P] [US3] Create `tools/hybrid-cores/hcoff.nsh` per contracts/efi-entries.md. Build the text from the `boot-args` in `EFI/OC/config.plist` and compare them with a script, not by eye.
  - `boot-args` is an ASCII variable without a null terminator, so use the shell's `="ascii-string"` form, not `L"..."`.
  - Pass `-bs -rt -nv` too. The shell ignores them if the variable exists and needs them if it does not.
  - Print the variable afterwards and check the shell's last error. Show a clear message and stay in the shell if the write failed; exit to the picker only on success.
- [X] T015 [US3] Add to `knowledge/cpu-cores.md`: how to turn the feature off for one start, the rollback steps by link to quickstart.md section 7, and the rule that `hcoff.nsh` must be updated whenever `boot-args` changes (FR-012). That topic does not own `boot-args`, so also add a short pointer to the rule at the `boot-args` line in `knowledge/config-plist.md`. Mark the switch `[?]` until T025. Depends on T013, T014.

**Checkpoint**: Both ways back exist in writing.

---

## Phase 6: User Story 4 - Update macOS only when the component supports it (Priority: P3)

**Goal**: One short check before and after each macOS update.

**Independent Test**: Follow the recorded check on macOS 26.7.4 and compare the result with the one stated in the topic.

- [X] T016 [US4] Add the update check to `knowledge/cpu-cores.md` (FR-014, FR-015), from quickstart.md section 9: before, the version must be in the "Compatibility" section of the upstream README; after, `sh hctest.sh info` and what it must show. Link to the `-btleadv` rule in `knowledge/kexts.md` instead of copying it. State that 26.7.4 was installed before this rule, and whether upstream lists it today. Depends on T015 (same file).

**Checkpoint**: All four stories are prepared.

---

## Phase 7: Delivery - knowledge base, commit, USB disk

- [X] T017 Update `knowledge/kexts.md` to 26 bundles / 30 entries (28 enabled): status line, `## Now`, the load order (new row 13, later rows +1, CpuTopologyRebuild **Enabled=false**), the `ctrsmt=full` remark and the log. Say that `ProvideCurrentCpuInfo` stays on without CpuTopologyRebuild (research.md R2). Link to `knowledge/cpu-cores.md` for reasons. Only 274 bytes are free, so trim in the same edit. In `knowledge/usb-mapping.md`, remove the load-order numbers "#22–23" and keep the link, because the new row makes them wrong. Depends on T012, T013.
- [X] T018 [P] Update `knowledge/opencore-efi.md`: bundle count, status, and a new log entry that says the EFI is not started yet. The log already has 10 entries, so delete the oldest. Depends on T012.
- [X] T019 Add the Index line for `cpu-cores` to `AGENTS.md`. Only 32 bytes are free, so shorten another line without losing a rule. Then `python scripts/kb_lint.py` exits 0. Depends on T016, T017, T018.
- [X] T020 Commit the EFI, tools, topics and `specs/004-intel-hybrid-cores/`. Depends on T008, T014, T019.
  - Stage by name: `tools/hybrid-cores/`, `EFI/OC/Kexts/IntelHybridCores.kext/`, `knowledge/cpu-cores.md`, `knowledge/kexts.md`, `knowledge/opencore-efi.md`, `knowledge/usb-mapping.md`, `knowledge/config-plist.md`, `AGENTS.md` and `specs/004-intel-hybrid-cores/`. The config is already staged from T012.
  - Before committing, search the staged content for the four real SMBIOS values and print only match counts. All must be 0.
  - Use plain `git commit` (no `-a`, no paths, because either could commit the real config). Confirm `S` again.
- [X] T021 (macOS: use "Continue here", step 4) Update only the **USB** disk (FR-011) with "Copy to USB from Windows" in `knowledge/opencore-efi.md`: back up its EFI to `C:\Users\ExpertBook\OC-backups\EFI-usb-<date>-pre-hybridcores\` (real SMBIOS, never commit), stage with LF line endings, and copy only what differs. Copy `hcoff.nsh` and `hctest.sh` to the partition root. Then check: neither script has CR characters (`core.autocrlf=true` can add them), all files match the staging copy by hash, `ocvalidate` exits 0 on the USB config, its SMBIOS values are unchanged (compare hashes, do not print), and the `speed` code and loop count in `hctest.sh` are the ones used in T006. Depends on T006, T020.

**Checkpoint**: The USB disk is ready for the first start. The internal disk is unchanged.

---

## Phase 8: Hardware acceptance (USB boot disk)

**Purpose**: Prove the success criteria. Follow `specs/004-intel-hybrid-cores/quickstart.md`, and put raw output under "Result", never a serial, MLB, ROM or UUID.

If macOS does not start in T022-T026: try the same start once more. If it fails again, the feature is blocked: use `hcoff.nsh` (quickstart section 6) or start from the internal disk, roll back (section 7), and go to T029. T027 has its own retest rule.

- [X] T022 [US1] OWNER: `specs/004-intel-hybrid-cores/quickstart.md` section 3, first start from USB (SC-001, FR-004, FR-005, FR-007).
  - [X] macOS starts from the USB disk
  - [X] `sh hctest.sh info` exits 0: state 1, selftest `ok`, 2 / 4 performance, 8 / 8 efficiency, 10 / 12 in total
  - [X] CPU History shows 12 graphs: 4 Performance, 8 Efficiency
  - [X] About This Mac shows the same CPU name as in T006. If not, record it and go on: it does not block, but T031 needs the owner's waiver
  - Wrong core counts or labels block the feature (SC-001): go to T029.
  - Exit 0 alone is not a pass: `info` also exits 0 when the kext is not loaded. The output must show state 1.
  - **Stop** if the state is not 1 or the selftest is not `ok`. Save `sysctl debug.hc_stat debug.hc_selftest debug.hc_log`, then:
    - `feature: not loaded`: check that `sysctl kern.bootargs` has no `-hcoff`, and that the USB config has the entry with `Enabled=true` and the bundle on disk. Fix and start again. If all of that is right, go to T029.
    - State 6: CpuTopologyRebuild is still on. Fix the USB config and start again.
    - Any other state, or state 1 with a selftest that is not `ok`: scheduling does not count as active (FR-007). Go to T029.
  - Result: 2026-12-23, 26.7.4 (25G429): `info` exit 0, state 1, selftest ok, 2 / 4, 8 / 8, 10 / 12; CPU name `12th Gen Intel(R) Core(TM) i5-1235U`. Owner: CPU History shows 4 Performance + 8 Efficiency graphs; About This Mac shows the same CPU name as before.
- [ ] T023 [US1] OWNER: `specs/004-intel-hybrid-cores/quickstart.md` section 4, on the charger, other apps closed (SC-002 to SC-004, FR-006). Exit 3 is not a result: close apps or connect the charger and repeat. Exit 1 blocks the feature: go to T029.
  - [ ] `sh hctest.sh place; echo $?` (about 95 s)
  - [ ] `sh hctest.sh speed <median from T006>; echo $?` (about 3 minutes)
  - Result (E share, P share, 3 times, median, difference): 2026-12-23: `place` no result (exit 3, idle 0.51 busy CPUs). `speed` 46.34 / 39.97 / 30.43 s, median 39.97 s, **+97 %: SC-004 FAILED, blocks the feature** -> T029. Diagnostics: mode 0 median 32.19 s (+59 %), mode 4 median 28.21 s (+39 %).
- [X] T024 [US1] OWNER: `specs/004-intel-hybrid-cores/quickstart.md` section 5, devices (SC-007, FR-010).
  - [X] Wi-Fi, Bluetooth, trackpad, keyboard, graphics and battery status work as before. If one stopped working, start from the internal disk to confirm that it works there; if it does, the feature is blocked: go to T029
  - Result: 2026-12-23, owner: all devices work as before, including battery status.
- [ ] T025 [US3] OWNER: `specs/004-intel-hybrid-cores/quickstart.md` section 6, off for one start.
  - [ ] After `hcoff.nsh`, `sysctl debug.hc_stat` reports an unknown name and `sysctl kern.bootargs` ends with `-hcoff`
  - [ ] After a normal restart, state 1 is back and `-hcoff` is gone
  - If it does not work, note the shell's message. Try the alternatives in research.md R8. If none works, the feature can still be used, but US3 scenario 3 and FR-012 fail, so T031 cannot set the spec to complete unless the owner waives them.
  - Result:
- [ ] T026 [US3] OWNER: `specs/004-intel-hybrid-cores/quickstart.md` section 7, timed rollback on the **USB** config (SC-006).
  - [ ] After the rollback and a restart, `sh hctest.sh info` prints `feature: not loaded`, in under 10 minutes
  - [ ] Set both values back, restart: state 1
  - 10 minutes or more does not block, but T031 needs the owner's waiver.
  - Result (minutes):
- [ ] T027 [US3] OWNER: `specs/004-intel-hybrid-cores/quickstart.md` section 8, stability (SC-005). Do this last, because T025 and T026 change the setup. A failed start sets the count back to 0. After the first crash, freeze or failed start, save the panic report and do the whole task again, once. If it happens again, the feature is blocked: go to T029.
  - [ ] 10 starts in a row from USB, at least 3 from power-off, each with state 1
  - [ ] 2 hours of normal use: no crash, no freeze, no new panic report
  - Result (starts, from power-off, failures, panic reports):
- [ ] T028 [US4] OWNER: Follow the update check in `knowledge/cpu-cores.md` on the current macOS version, as written there.
  - [ ] It is clear from the text whether an offered version may be installed
  - [ ] The "after" check gives the stated result
  - Result:

---

## Phase 9: Decision and records

- [ ] T029 [US2] Compare the results of T022-T027 with both tables under "Results and what they decide" in data-model.md, and record the outcome in `knowledge/cpu-cores.md`.
  - **Nothing blocks**: note that no fork is made (FR-002).
  - **Something blocks** (FR-007): record the diagnostics. No other setting is left to try: the only known one that turns scheduling back on is CpuTopologyRebuild off (state 6, handled in T022), and the optional ones in research.md R5 stay off (FR-008). OWNER: roll back the **USB** config too (quickstart.md section 7, without setting the values back), start from USB, and confirm that `sh hctest.sh info` prints `feature: not loaded`. Then undo the two changes in the project EFI by the rollback in contracts/efi-entries.md, on the local and the committed config with the checks from T011 and T012; correct `knowledge/kexts.md` and `knowledge/opencore-efi.md`; draft an upstream issue in `$TMP` without personal data. Ask the owner before posting it, and let the owner choose between waiting and a separate fork feature.
  - Result: 2026-12-23: blocked by SC-004. Configs rolled back (ocvalidate exit 0, SMBIOS unchanged). Owner: wait for a better release, no fork. Open: USB start check; upstream issue not drafted.
- [X] T030 Record all results in `knowledge/cpu-cores.md` as `[V date how]` facts, replace the `[?]` ones they settle, and delete resolved `## Open` items. Mark a result below target as such. Replace "not started yet" in `knowledge/kexts.md` and `knowledge/opencore-efi.md`. `python scripts/kb_lint.py` exits 0. Depends on T029.
- [X] T031 Set the status in `specs/004-intel-hybrid-cores/spec.md` to complete only if SC-001 to SC-007, FR-001 to FR-015 and the acceptance scenarios all passed, or the owner waived the failed ones; name each waiver and its reason in the spec. List a scenario whose condition did not occur (for example an unsupported macOS version) as not tested; it does not block. Otherwise list what is missing or skipped. Commit with the T020 checks. Then ask the owner about pushing and a pull request to `main`; before a push, search every commit in `origin/main..HEAD` for the four real SMBIOS values (counts only, all 0). Depends on T030.
  - Result: 2026-12-23: closed as **blocked**, not complete, no waivers. Failed: SC-004. No result: SC-002, SC-003. Not run: SC-005, SC-006, T025-T028. Passed: SC-001, SC-007. Not confirmed: automatic installation of macOS updates is off (T006).

---

## Dependencies & Execution Order

```text
T001 -> T002 -> T003 -> T004 -> T005 -> T006 (owner) ------------------\
                  \                                                     \
                   T007 -> T008 -------------------------------\         \
T001 -> T009, T010 -> T011 -> T012 -> T017, T018 -> T019 -> T020 -> T021 -> T022 -> ... -> T031
T013 -> T015 -> T016 -------------------------------/      /
T014 -----^-----------------------------------------------/
```

- **T006 blocks only T021.** The Windows work in Phases 3-7 up to T020 can go on while the owner measures. If T006 then changes the loop count, `hctest.sh` needs one more commit before T021.
- **US1**: needs Phase 2.
- **US2**: T013 needs no other story. T029 needs the test results.
- **US3**: T014 needs only T001. T015 extends the topic from T013.
- **US4**: T016 extends the same topic, so it comes after T015.
- **Phase 8**: T022 first; T023 and T024 in any order; T025, T026, then T027; T028 any time after T022.

## Parallel Examples

- **Phase 2**: none; every task builds on the same script. The test cases inside T004 run at the same time.
- **US1**: T007 (`hctest.sh`), T009 (download) and T010 (edit script).
- **US2 with US3**: T013 (`cpu-cores.md`) with T014 (`hcoff.nsh`).
- **US4**: none; it edits the same topic as US3.
- **Phase 7**: T017 (`kexts.md`) with T018 (`opencore-efi.md`).
- **Phase 8**: none. Load tests must run alone, or they measure each other.

## Implementation Strategy

**Recommended (as in the plan)**: T001-T005, then hand T006 to the owner. Finish T007-T020 in Windows meanwhile, update the USB once, and test in one session.

**MVP first**: Phases 1-3, T013, T014, T015, Phase 7, then T022-T024. This gives working core scheduling with a written decision, the off switch and the rollback steps. T014 and T015 stay in the MVP although they belong to US3, because no first start should happen without them. T019 then does not wait for T016.

**Stop points**: a failed baseline (T001), no start from the internal disk (T006), a release that does not match its checksum (T009), any secret match (T020, T031), and a state other than 1 or exit code 1 on the laptop (T022, T023).
