# Feature Specification: P-core and E-core awareness in macOS

**Feature Branch**: `004-intel-hybrid-cores`

**Created**: 2026-12-23

**Status**: Draft

**Input**: User description: "I want to install the IntelHybridCores kext for macOS can know about the Intel chip P-cores E-cores, find the fork that support my i5 1235U, or the origin kext, or investigate if I need to fork and develop for my cpu."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - macOS knows the two core types and uses them (Priority: P1)

The owner of the ASUS ExpertBook B1402CBA (i5-1235U: 2 P-cores with 2 threads each, 8 E-cores) wants macOS to tell the core types apart. Background work should go mainly to E-cores, and the app in use should get the P-cores.

**Why this priority**: This is the whole feature. With only 2 P-cores, background work on them directly slows the app in use.

**Independent Test**: Start macOS from the USB boot disk, read the reported core counts, then run a fixed background load and a single foreground load and measure the use of each core type.

**Acceptance Scenarios**:

1. **Given** macOS started with the feature, **When** the owner reads the core information, **Then** it shows 2 performance cores with 4 threads and 8 efficiency cores with 8 threads: 10 cores and 12 threads in total.
2. **Given** macOS started with the feature, **When** the owner opens CPU History in Activity Monitor, **Then** each of the 12 graphs is labelled Performance or Efficiency, 4 and 8 respectively.
3. **Given** an otherwise idle laptop, **When** 4 background loads run, **Then** most of their work runs on E-cores.
4. **Given** an otherwise idle laptop, **When** 1 foreground load runs, **Then** most of its work runs on a P-core.

---

### User Story 2 - Use a trusted component, develop only if needed (Priority: P2)

The owner wants to know whether the original component, an existing fork or a new fork is right for this CPU, with the reason recorded.

**Why this priority**: An unneeded fork is code the owner must maintain at every macOS update.

**Independent Test**: Read the recorded decision, check its evidence, and compare it with the result of the first test start.

**Acceptance Scenarios**:

1. **Given** the original and its public forks, **When** the owner reads the decision, **Then** it names the chosen source and version, says what each fork adds, and separates verified facts from expectations.
2. **Given** the chosen component activates fully on this laptop, **When** the tests pass, **Then** no fork is made.
3. **Given** the chosen component does not activate fully, **When** its own diagnostics show a cause that settings cannot fix, **Then** the owner gets that evidence and decides whether to report it upstream or start a separate fork feature.

---

### User Story 3 - Try it safely and go back (Priority: P2)

The owner tries the feature from the USB boot disk first and can return to the current setup.

**Why this priority**: The feature changes how the system assigns work to cores very early in startup, so a fault could stop macOS from starting.

**Independent Test**: Start from the USB boot disk several times, then restore the previous setup and start again.

**Acceptance Scenarios**:

1. **Given** the feature is only on the USB boot disk, **When** that disk fails to start macOS, **Then** the owner can start from the unchanged internal disk as before.
2. **Given** the feature is installed, **When** the owner follows the rollback steps, **Then** the previous CPU setup is back at the next start.
3. **Given** the feature is installed, **When** the owner turns it off for one start from the boot menu, **Then** macOS starts without its core scheduling.

---

### User Story 4 - Know the state after a macOS update (Priority: P3)

After a macOS update, the owner checks whether the feature still works.

**Why this priority**: The feature depends on macOS internals that can change with any update, but it is useful without this check.

**Independent Test**: Follow the recorded check on the current macOS version and compare the result with the expected one.

**Acceptance Scenarios**:

1. **Given** a macOS version the component does not recognise, **When** macOS starts, **Then** the unrecognised parts stay off, macOS still starts, and the check shows what is off.

### Edge Cases

- **Conflict with the current CPU topology component**: Its present mode presents E-cores as extra threads of P-cores, which makes the new component turn its scheduling off. The two must not run together in that mode.
- **Partial activation**: Correct labels do not prove that scheduling works. Each is checked separately.
- **CPU identity override**: The EFI presents the CPU to macOS as an older model. Core detection must still find both types.
- **CPU name**: Changed core totals could change the processor name in About This Mac, which is correct today.
- **Intermittent start failure**: An early version of the component had one, so one successful start is not enough evidence.
- **Saturated load**: When all cores are busy, no speed gain is expected.

## Requirements *(mandatory)*

### Functional Requirements

**Choice of component**

- **FR-001**: The feature MUST record which source was chosen (original, existing fork or new fork), its exact version, and the reason, and MUST cover every public fork found.
- **FR-002**: The original MUST be used unless a test on this laptop shows a fault that a setting cannot fix and a fork does.
- **FR-003**: The installed file MUST come from the chosen project's published release and match its published checksum. The version MUST include the fix for the known intermittent start failure.

**Behaviour in macOS**

- **FR-004**: macOS MUST report 2 performance cores with 4 threads and 8 efficiency cores with 8 threads.
- **FR-005**: Activity Monitor MUST label each CPU with its correct core type.
- **FR-006**: Background work MUST prefer E-cores and foreground work MUST prefer P-cores. Background work MAY use P-cores when the E-cores are full.
- **FR-007**: The component's own diagnostics MUST report that scheduling is active, not only that the component is loaded.
- **FR-008**: Optional power-limit, throughput and strict background settings MUST stay at their defaults (off).

**Compatibility and safety**

- **FR-009**: The current CPU topology component MUST be disabled or set to a mode that works with the feature. The choice and reason MUST be recorded.
- **FR-010**: About This Mac MUST still show the correct processor name, and the devices that work today (Wi-Fi, Bluetooth, trackpad, keyboard, graphics, battery status) MUST keep working.
- **FR-011**: The feature MUST be tested from the USB boot disk before any copy to the internal disk.
- **FR-012**: The owner MUST have written steps to roll back and to turn the feature off for a single start.
- **FR-013**: The boot configuration MUST pass the project's existing validation with no errors.
- **FR-014**: The project knowledge base MUST record the component, version, settings, test results and the check to run after a macOS update.

### Key Entities

- **Component decision**: chosen source, version, checksum, reason, forks considered, and what remains unproven.
- **Core map**: the CPUs macOS sees, each with its type and, for P-core threads, its sibling.
- **Test record**: macOS version, activation state, core counts, load measurements, and number of starts.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: macOS reports 10 cores (2 performance, 8 efficiency) and 12 threads, and all 12 CPU graphs have the correct label.
- **SC-002**: With 4 background loads for 20 seconds on an otherwise idle laptop, at least 70 % of their CPU time is on E-cores.
- **SC-003**: With 1 foreground load for 20 seconds on an otherwise idle laptop, at least 80 % of its CPU time is on P-cores.
- **SC-004**: With 8 background loads running, a fixed foreground task takes no longer than with the current setup, using the median of 3 runs each and allowing 5 % for noise.
- **SC-005**: 10 starts in a row from the USB boot disk succeed, at least 3 of them from power-off, followed by 2 hours of normal use with no crash or freeze.
- **SC-006**: The owner can return to the previous setup in under 10 minutes.
- **SC-007**: Every device listed in FR-010 works as it did before.

## Assumptions

- The original project, IntelHybridCores 0.5.1, is the starting choice and no fork is expected to be needed. It detects core types from the CPU itself and has no list of CPU models. Evidence: [research.md](research.md).
- No public report for the i5-1235U or macOS 26.7.4 was found. The published checks cover 26.7.2 and 26.7.3, so activation on this laptop is an expectation until tested.
- The goal is correct placement of work and a responsive system. Higher benchmark scores and longer battery life are not promised.
- As in feature 003, the feature is finished when the project EFI is ready and the tests pass from the USB boot disk. Copying it to the internal disk is a later step.
- The owner runs the tests in macOS on the laptop, because the EFI is prepared in Windows.
- The owner has a working internal-disk start as a fallback.
- Out of scope: writing a fork, CPU power-limit changes, turbo tuning, sleep, and other CPU models.
