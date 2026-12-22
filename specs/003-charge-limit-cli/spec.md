# Feature Specification: Battery charge limit (80 % / 100 %) with a command-line control

**Feature Branch**: `003-charge-limit-cli`

**Created**: 2026-12-22

**Status**: Complete (2026-12-22), with tests skipped by the owner, who will fix problems if they appear. Passed: SC-003, SC-005, SC-008. Partly seen: SC-001 (80 % held for 18 minutes, not 2 hours), SC-002 (charged to 84.7 % real charge, not 99 %), SC-006 (2 normal starts, not 5). Not tested: SC-004 (80 % applied again after a restart or power-off), SC-007 (full charge after removal; the uninstall itself worked).

**Input**: User description: "from above I want a spec to manage the feature support charging limit 80, 100 and adjust through a cli"

## Clarifications

### Session 2026-12-22

- Q: Where should the macOS kext and command-line tool be built, given that the last build step can't run on Windows? → A: GitHub builds them on a Mac, from branch `003-charge-limit-cli` pushed to the owner's public repository; the result is downloaded in Windows.
- Q: When is this feature finished: when the EFI in this repo is ready, when it works from the USB disk, or when it also runs from the internal disk? → A: When the repo EFI is ready and the hardware tests pass from the USB boot disk. Copying it to the internal disk is a separate, later step.
- Q: Should changing the limit always ask for the administrator password, or should the owner's own macOS account be able to change it without one? → A: Always require administrator rights.
- Q: When the owner sets 100 %, should it stay at 100 % until they change it, or go back to 80 % by itself? → A: It stays at 100 %, including after restarts, until the owner sets 80 again.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Switch the limit from the command line (Priority: P1)

The owner of the ASUS ExpertBook B1402CBA mostly works on AC power in macOS. They want charging to stop at 80 % to slow battery wear, as MyASUS does on Windows, and to switch back to 100 % before a trip. They do this with one command, without rebooting or starting Windows.

**Why this priority**: This is the whole feature. macOS has no working charge limit on this laptop today.

**Independent Test**: In macOS, set 80 with the battery below 80 % on AC power and watch charging stop near 80 %. Then set 100 and watch charging continue.

**Acceptance Scenarios**:

1. **Given** the battery is below 80 % and on AC power, **When** the owner sets the limit to 80, **Then** the command reports that the battery controller accepted it, and charging stops near 80 %.
2. **Given** the limit is 80 and charging has stopped, **When** the owner sets the limit to 100, **Then** charging resumes and can reach full.
3. **Given** any current limit, **When** the owner enters a value other than 80 or 100 (for example 79, 85, 101 or text), **Then** the command refuses it, names the two allowed values, and changes nothing.
4. **Given** the owner has no administrator rights in the session, **When** they try to set a limit, **Then** the command refuses, says administrator rights are needed, and changes nothing.

---

### User Story 2 - See the current limit (Priority: P2)

The owner checks which limit is active, for example after using Windows. A future app needs the same answer in a form a program can read.

**Why this priority**: Without a read-back the owner can only guess, but setting the limit is already useful alone.

**Independent Test**: Set each value, read it back, and compare. Read it once in the program-readable form.

**Acceptance Scenarios**:

1. **Given** a limit was set, **When** the owner asks for the current limit with administrator rights, **Then** the command shows the value held by the battery controller now.
2. **Given** no administrator rights, **When** the owner asks for the current limit, **Then** the command shows the last known value and says that it may be out of date.
3. **Given** the battery controller holds a setting that is neither 80 nor 100, **When** the owner reads the limit, **Then** the command says the setting is unknown and does not guess.
4. **Given** a program asks for the limit, **When** it requests program-readable output, **Then** it gets the limit and whether the value is fresh or last known.

---

### User Story 3 - The limit survives a restart (Priority: P3)

The owner chooses a limit once. It is active again after each macOS start, even if Windows or a power-off changed it.

**Why this priority**: It removes a repeated manual step. Without it the owner can still run the command after each start.

**Independent Test**: Set 80, shut down fully, start macOS, and read the limit without setting it again.

**Acceptance Scenarios**:

1. **Given** the owner last set 80, **When** macOS starts, **Then** the limit is 80 with no action by the owner.
2. **Given** Windows changed the limit, **When** macOS starts, **Then** the owner's saved macOS choice is applied again.
3. **Given** setting a new limit failed, **When** macOS next starts, **Then** the previous saved choice is applied, not the failed one.
4. **Given** the owner last set 100, **When** macOS restarts, **Then** the limit is still 100.
5. **Given** the owner never set a limit, **When** macOS starts, **Then** the feature changes nothing.

---

### User Story 4 - Install and remove safely (Priority: P3)

The owner tries the feature from the USB boot disk first, and can remove it without side effects.

**Why this priority**: The feature adds a low-level component that could stop macOS from starting, so a way back is needed.

**Independent Test**: Install on the USB boot disk, start macOS, use the feature, remove it, and start again.

**Acceptance Scenarios**:

1. **Given** the updated EFI on the USB boot disk, **When** macOS starts, **Then** it starts normally and the limit is unchanged until the owner, or their saved choice, sets one.
2. **Given** the USB boot disk does not start macOS, **When** the owner starts from the unchanged internal disk, **Then** macOS works as before.
3. **Given** the feature is installed, **When** the owner sets 100 and follows the removal steps, **Then** the battery charges to full and no part of the feature runs at the next start.

### Edge Cases

- **Low-level component not loaded**: The command says so and exits with its own error code. It never reports success.
- **Battery controller does not answer, or does not keep the value**: The command reports a failure, and the saved choice stays as it was.
- **Battery already above 80 % when 80 is set**: Charging stops. The feature does not force a discharge.
- **Limit left behind after removal**: The battery controller may keep the last limit, so the removal steps set 100 first.
- **Windows**: MyASUS may apply its own limit while Windows runs. The feature has no effect in Windows.
- **AsusSMC**: It also controls the limit and can force 80. The two must not be loaded together.
- **BIOS update**: If the firmware no longer offers the vendor's method, the feature stays inactive and the command reports it as not available.
- **Damaged saved choice**: At startup it is rejected and nothing is written to the battery controller.

## Requirements *(mandatory)*

### Functional Requirements

**Control**

- **FR-001**: Users MUST be able to set the charge limit to 80 % or 100 % from the macOS command line, without a restart.
- **FR-002**: The feature MUST refuse every other value, at each layer that accepts one, before anything is written.
- **FR-003**: The feature MUST change the limit only through the laptop vendor's own firmware method, the one MyASUS relies on. It MUST NOT write battery settings directly.
- **FR-004**: After each change, the feature MUST read the setting back and report success only if it matches the request.
- **FR-005**: Changing the limit MUST always require administrator rights, enforced by the low-level component and not only by the command. There MUST be no setting that turns this off.

**Reading**

- **FR-006**: Users MUST be able to read the current limit. The output MUST tell a fresh value from a last known one, and MUST report an unrecognised setting as unknown.
- **FR-007**: The command MUST offer program-readable output for the current limit.
- **FR-008**: The command MUST use a different exit code for each of: success, operation failed, wrong usage, low-level component not running, and administrator rights missing.

**Persistence**

- **FR-009**: The feature MUST save the limit only after a verified change, and MUST apply the saved limit at each macOS start. Both 80 and 100 stay in force until the owner sets the other value; the feature MUST NOT switch back by itself.
- **FR-010**: With no saved limit, or a damaged one, the feature MUST NOT change the limit at start.

**Safety and delivery**

- **FR-011**: Loading the feature MUST NOT change the battery setting by itself. Windows behaviour MUST stay unchanged.
- **FR-012**: The feature is complete only when the repo EFI holds it and all success criteria pass with macOS started from the USB boot disk. The internal disk's EFI MUST stay unchanged as the way back.
- **FR-013**: The updated EFI configuration MUST pass the OpenCore 1.0.8 validator, and every registered component MUST exist on disk.
- **FR-014**: The feature MUST have documented install, test and removal steps. Removal MUST set the limit to 100 % first. The only exception is a removal that the owner explicitly forces because 100 % cannot be set, for example when the low-level component is not running. It MUST warn that the battery controller may keep its last limit.
- **FR-015**: No machine secret (serial, MLB, ROM, UUID) may appear in any committed or published file.
- **FR-016**: The macOS components MUST be built by the owner's public GitHub repository on a Mac, from the feature branch, and the owner MUST be able to download the result in Windows. Only if that build cannot be made to work MAY they be built in macOS from the same pushed commit. Either result MUST be checked before it is added to the EFI.
- **FR-017**: The owning knowledge topics MUST match the disk after each step, and record hardware test results as verified facts.

### Key Entities

- **Charge limit**: The level at which charging stops. Allowed values are 80 and 100. It is held by the battery controller, outside macOS.
- **Saved choice**: The last limit that was set and verified in macOS. It is applied at each start.
- **Limit reading**: The answer to "what is the limit now": 80, 100 or unknown, plus fresh or last known.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: With 80 set and AC power connected, the battery's real charge stays between 78 % and 82 % for at least 2 hours.
- **SC-002**: With 100 set, the same battery charges past 82 % and reaches at least 99 % real charge.
- **SC-003**: The owner can change the limit with one command, and gets a verified result within 5 seconds.
- **SC-004**: The saved limit is active within 1 minute of login in 3 of 3 restarts and 2 of 2 full power-offs.
- **SC-005**: 100 % of tested invalid values are refused, with the limit and the saved choice unchanged.
- **SC-006**: macOS starts normally in 5 of 5 starts with the feature installed, with no crash caused by it.
- **SC-007**: After removal, the battery charges to at least 99 %, and no part of the feature is running.
- **SC-008**: 0 machine secrets appear in committed or published files.

## Assumptions

- The feature is for this laptop only: ASUS ExpertBook B1402CBA with BIOS 317, macOS Tahoe 26. Other models and BIOS versions are untested.
- Values from 81 to 99 are out of scope (owner's decision, 2026-12-22), because the vendor's method does not fully handle them.
- The graphical app is out of scope and comes later. This feature only gives it a stable command, readable output and exit codes. The app will need its own helper with administrator rights, approved once by the owner.
- A temporary "charge to full once" mode is out of scope. The app may add it later.
- Sleep stays disabled on this laptop, so applying the limit again after wake is out of scope.
- "Real charge" is `CurrentCapacity` / `MaxCapacity` of `AppleSmartBattery`, not the percentage macOS displays (owner's decision, 2026-12-22, after the first charging test). The controller stopped at 79.6 % real charge while macOS displayed 84 %. Real charge is what the controller limits; the 78-82 % range is unchanged.
- "Stops at 80 %" allows a tolerance of 2 points, because the battery controller and macOS may round differently.
- A first draft of the components exists in `tools/charge-limit/`. It is checked only in Windows, never loaded in macOS, and is not yet part of the EFI. Planning should review it against this spec, not assume it is finished.
- The macOS components cannot be fully built in Windows, so the source becomes public through the remote build (approved by the owner, 2026-12-22). The owner is told before the first push. Building in macOS stays the fallback if the remote build fails.
- Copying the finished EFI to the internal disk is out of scope. The owner does it later.
- Hardware tests are done by the owner, who also copies the repo EFI to the USB boot disk. Background facts live in `knowledge/battery-charge-limit.md`.
