# Feature Specification: Add USBToolBox USB map to the OpenCore EFI

**Feature Branch**: `002-usbtoolbox-kexts`

**Created**: 2026-12-20

**Status**: Complete (2026-12-21; USB-C lanes open in knowledge/usb-mapping.md)

**Input**: User description: "create feature branch to add USBToolBox kexts to Open Core EFI, you need to read the USBToolBox to know how to install the USBToolBox kexts in Open Core EFI and configure the config.plist."

## Clarifications

### Session 2026-12-20

- Q: Ship the built `UTBMap.kext` as-is, or rebuild after proving the USB-C SuperSpeed lanes? → A: Ship as-is (incl. HS02 and the guessed USB-C SS lanes); proving the lanes stays an Open item for later.
- Q: What happens to the `USBToolBox/` working folder? → A: Commit nothing from it; add the whole folder to `.gitignore`.
- Q: Should the feature also copy the updated EFI to the USB stick or internal SSD? → A: No. Repo `EFI/` only; the owner copies it to a boot disk themselves.
- Q: Keep `SSDT-USB-Reset` loaded alongside the kexts? → A: No. Disable its entry (file stays on disk). USBToolBox removes RHUB itself. Fallback = disable both kext entries and re-enable the SSDT.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - EFI carries the finished USB map (Priority: P1)

The owner of the ASUS ExpertBook B1402CBA already built a USB port map on Windows (`USBToolBox/UTBMap.kext`, 10 ports). They want the EFI in the repo to load that map and its required companion driver (`USBToolBox.kext` 1.2.0 from `USBToolBox/USBToolBox-1.2.0-RELEASE.zip`). Then macOS sees only the real ports, with the right connector types, and stays under the 15-port limit without the `XhciPortLimit` workaround.

**Why this priority**: This is the whole feature. Without both drivers present and registered in the right order, the map does nothing, or the boot fails because a driver is missing a dependency.

**Independent Test**: Read the repo EFI: both bundles are in the kext folder, the boot configuration lists them in the right order, and the OpenCore validator passes. No boot is needed.

**Acceptance Scenarios**:

1. **Given** the current EFI (22 bundles, no USB map), **When** the feature is applied, **Then** the EFI holds exactly two new bundles, `USBToolBox.kext` and `UTBMap.kext`, and the boot configuration lists both as enabled.
2. **Given** the updated configuration, **When** it is checked against the load order, **Then** `USBToolBox.kext` loads before `UTBMap.kext`, because the map declares the driver as a dependency.
3. **Given** the updated EFI, **When** the OpenCore 1.0.8 validator runs on the configuration, **Then** it exits cleanly, and every registered kext exists on disk and every kext on disk is registered.
4. **Given** the release zip, **When** its contents are added, **Then** the discovery-only `UTBDefault.kext` and the debug-symbol bundle are **not** added to the EFI.
5. **Given** the updated configuration, **When** the ACPI list is read, **Then** the `SSDT-USB-Reset` entry is disabled and its file is still in the ACPI folder.

---

### User Story 2 - USB ports work in macOS with the map (Priority: P2)

The owner boots macOS Tahoe from the updated EFI. The mapped external ports and internal devices work, and no unmapped port shows up.

**Why this priority**: This is the real goal of a USB map, but it can only be checked on hardware after Story 1 is done.

**Independent Test**: After the owner copies the repo EFI to the USB stick themselves, boot from it and test each port and internal device from the map table in `knowledge/usb-mapping.md`.

**Acceptance Scenarios**:

1. **Given** macOS booted with the map, **When** the owner plugs a USB 2 device into each of the 4 external ports, **Then** each port detects it.
2. **Given** macOS booted with the map, **When** the owner plugs a USB 3 device into the right USB-A port, **Then** it connects at SuperSpeed.
3. **Given** macOS booted with the map, **When** the owner checks the internal devices, **Then** the webcam and Bluetooth still work.
4. **Given** macOS booted with the map, **When** the owner inspects the USB controllers, **Then** XHCI shows exactly 9 ports (HS01–HS07, SS01–SS02, as USBToolBox renamed them) and TXHC shows exactly 1 (SS01), each with the connector type in data-model.md PortMap. No other ports appear.

---

### User Story 3 - Knowledge base reflects the change (Priority: P3)

The project rules require the owning topics to be updated after any kext or config change. So the kext list, the USB mapping status and the EFI layout must match the disk.

**Why this priority**: This keeps the knowledge base trustworthy ("disk wins"), but the EFI works without it.

**Independent Test**: Compare `knowledge/kexts.md`, `knowledge/usb-mapping.md` and `knowledge/opencore-efi.md` against `EFI/OC/` and run the knowledge-base lint.

**Acceptance Scenarios**:

1. **Given** the updated EFI, **When** the topics are read, **Then** the bundle count, entry count, load order table and USB map status match the disk, and the earlier "UTBMap/USBToolBox excluded" and "boot first with no USB kexts" statements are removed or replaced.
2. **Given** the updated topics, **When** the knowledge-base lint runs, **Then** it passes within the topic budgets.

---

### Edge Cases

- **Map without companion driver**: If only `UTBMap.kext` were added, it would not load, because it is codeless and depends on `com.dhinakg.USBToolBox.kext`. Both must ship together, or neither.
- **Wrong order**: If the map is listed before its driver, the dependency is unmet when the map is linked. The order must put the driver first.
- **Map is wrong for a USB-C SuperSpeed lane**: The USB-C SS lanes (XHCI SS02, TXHC port 2) are guessed from ACPI companions and are not proven. A USB 3 device on USB-C may fall back to USB 2 speed. That is a known limit, not a failure of this feature. The topic's Open item stays.
- **Map misbehaves at boot (missing ports, hang at USB)**: The owner uses the FR-009 fallback to return to the previous SSDT-only state. That state is known-valid because XHCI exposes 16 ports and only the unused port 16 is cut.
- **SSDT and driver both active**: Running both would remove RHUB twice. That's harmless but redundant. The SSDT is disabled so that exactly one mechanism owns RHUB removal at a time.
- **Fingerprint port HS02 is in the map**: It was meant to be dropped but stayed in the build. It is harmless (no macOS driver) and is accepted as-is.
- **Real-SMBIOS local config**: The local `config.plist` holds real SMBIOS values and is hidden from git. Edits must keep those values, and no serial, MLB, ROM or UUID may appear in commits, specs or topics.
- **Other EFI copies (USB stick, internal SSD)**: These are not updated by this feature. The owner copies the validated repo EFI to a boot disk themselves, so no backup or copy step is part of the tasks.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The EFI MUST include `USBToolBox.kext` version 1.2.0, taken unchanged from the official release zip already in `USBToolBox/`. It is the newest release, and the only one whose notes mention Tahoe ("Tahoe support (WIP)"). Whether it handles Tahoe's port properties is unverified until the hardware test (Story 2).
- **FR-002**: The EFI MUST include the owner-built `UTBMap.kext` from `USBToolBox/`, unchanged. That includes HS02 and the guessed USB-C SuperSpeed lanes; no rebuild happens before shipping.
- **FR-003**: The boot configuration MUST register both kexts as enabled, with bundle, executable and plist paths that match each bundle's real layout (the driver has an executable; the map has none).
- **FR-004**: The boot configuration MUST load `USBToolBox.kext` before `UTBMap.kext`.
- **FR-005**: The new entries MUST NOT change the relative order or settings of the existing 26 kext entries.
- **FR-006**: `XhciPortLimit` MUST stay disabled, and no other USB map or port-limit workaround may be added.
- **FR-007**: The EFI MUST NOT contain `UTBDefault.kext`, the `.dSYM` bundle, or any USB map from excluded sources (the `baobaoit` repo, `USB.OC.EFI-BACKUP`).
- **FR-008**: The updated configuration MUST pass the OpenCore 1.0.8 validator. There must be full parity between registered kexts and kexts on disk.
- **FR-009**: The change MUST have a simple fallback. Disabling the two kext entries and re-enabling the `SSDT-USB-Reset` entry must restore the exact previous USB behavior, with no file changes.
- **FR-010**: The committed configuration MUST keep the placeholder SMBIOS. The local real-SMBIOS configuration MUST get the same `Kernel > Add` and `ACPI > Add` changes, without exposing its secrets.
- **FR-011**: The owning knowledge topics (`kexts`, `usb-mapping`, `opencore-efi`, `acpi-ssdts`) MUST be updated to match the disk, with superseded facts removed and the lint passing.
- **FR-012**: The `USBToolBox/` working folder MUST be listed in `.gitignore`, and none of its files may be committed. The only copies in git are the two kexts in the EFI.
- **FR-013**: The `SSDT-USB-Reset` ACPI entry MUST be set to disabled while the USBToolBox kexts are enabled. Its `.aml` file MUST stay in `EFI/OC/ACPI/`, and its comment MUST say it is the fallback for USBToolBox.

### Key Entities

- **USBToolBox.kext (driver)**: The companion driver that applies a USBToolBox map to the USB controllers. It has an executable and is version 1.2.0.
- **UTBMap.kext (map)**: A codeless bundle with the owner's port selection. It covers XHCI ports 1, 2, 5, 6, 7, 8, 10, 13 and 14 and TXHC port 2, each with a connector type. It depends on the driver.
- **Kernel kext entry**: One registration per bundle in the boot configuration. Its position sets the load order.
- **Knowledge topics**: `knowledge/kexts.md`, `knowledge/usb-mapping.md`, `knowledge/opencore-efi.md` and `knowledge/acpi-ssdts.md`, which own the facts this change touches.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The validator reports 0 errors on the updated configuration, and a parity check finds 0 kexts registered but missing, or present but unregistered.
- **SC-002**: The EFI has 24 top-level kext bundles and 28 kext entries (2 more than before), with the driver ahead of the map. 9 SSDT files remain on disk, and 8 of them are enabled.
- **SC-003**: After boot on hardware, all 4 external ports detect a device (4/4), and the right USB-A port runs at SuperSpeed with a USB 3 device.
- **SC-004**: After boot on hardware, the webcam and Bluetooth still work (2/2 internal devices).
- **SC-005**: The FR-009 fallback takes exactly 3 enable/disable changes, with no file added or removed.
- **SC-006**: 0 secrets (serial, MLB, ROM, UUID) appear in any committed file.

## Assumptions

- The USB map in `USBToolBox/UTBMap.kext` (built 2026-12-20) is the final map for this feature. Proving the USB-C SuperSpeed lanes and re-mapping in macOS are later work, tracked in `knowledge/usb-mapping.md`.
- `USBToolBox.kext` 1.2.0 from the official release zip (2025-06-13 build) is trusted as the upstream release. No newer release is needed.
- Placement: the driver and map have no Lilu dependency. They go as a pair after the existing hardware kexts and before the Bluetooth/Wi-Fi block, so that `ForbiddenItlwm` stays last. The exact slot is decided in planning.
- This feature supersedes the earlier plan to "boot first with no USB kexts". The owner chose to add the map now, with the SSDT-only setup kept as a one-step fallback.
- USBToolBox removes RHUB from the ACPI plane by default (README: "Replaces SSDT-RHUB"), so disabling `SSDT-USB-Reset` loses no function [R README 2026-12-20].
- Hardware tests (Story 2) are done by the owner on the USB stick after the repo EFI is validated. The feature's deliverable ends at the repo `EFI/`. The owner copies it to the USB stick or the internal SSD.
- The downloaded `USBToolBox/` working folder (zip, `Windows.exe`, `usb.json`, loose `UTBMap.kext`) is local source material only. It is ignored by git, and a rebuild of the map means rescanning with USBToolBox.
