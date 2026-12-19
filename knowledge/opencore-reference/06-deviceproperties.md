<!-- Source: OpenCorePkg 1.0.8 Docs/Configuration.tex (same source as Configuration.pdf), converted with pandoc 3.9 -f latex -t gfm. Do not edit by hand; regenerate instead. -->

# DeviceProperties

## Introduction

Device configuration is provided to macOS with a dedicated buffer, called `EfiDevicePathPropertyDatabase`. This buffer is a serialised map of DevicePaths to a map of property names and their values.

Property data can be debugged with [gfxutil](https://github.com/acidanthera/gfxutil). To obtain current property data, use the following command in macOS:

```
ioreg -lw0 -p IODeviceTree -n efi -r -x | grep device-properties |
  sed 's/.*<//;s/>.*//' > /tmp/device-properties.hex &&
  gfxutil /tmp/device-properties.hex /tmp/device-properties.plist &&
  cat /tmp/device-properties.plist
```

Device properties are part of the `IODeviceTree` (`gIODT`) plane of the macOS I/O Registry. This plane has several construction stages relevant for the platform initialisation. While the early construction stage is performed by the XNU kernel in the `IODeviceTreeAlloc` method, the majority of the construction is performed by the platform expert, implemented in `AppleACPIPlatformExpert.kext`.

AppleACPIPlatformExpert incorporates two stages of `IODeviceTree` construction implemented by calling\
`AppleACPIPlatformExpert::mergeDeviceProperties`:

1.  During ACPI table initialisation through the recursive ACPI namespace scanning by the calls to\
    `AppleACPIPlatformExpert::createDTNubs`.

2.  During IOService registration (`IOServices::registerService`) callbacks implemented as a part of\
    `AppleACPIPlatformExpert::platformAdjustService` function and its private worker method\
    `AppleACPIPlatformExpert::platformAdjustPCIDevice` specific to the PCI devices.

The application of the stages depends on the device presence in ACPI tables. The first stage applies very early but exclusively to the devices present in ACPI tables. The second stage applies to all devices much later after the PCI configuration and may repeat the first stage if the device was not present in ACPI.

For all kernel extensions that may inspect the `IODeviceTree` plane without probing, such as `Lilu` and its plugins (e.g. `WhateverGreen`), it is especially important to ensure device presence in the ACPI tables. A failure to do so may result **in erratic behaviour** caused by ignoring the injected device properties as they were not constructed at the first stage. See `SSDT-IMEI.dsl` and `SSDT-BRG0.dsl` for an example.

## Properties

1.  `Add`\
    **Type**: `plist dict`\
    **Description**: Sets device properties from a map (`plist dict`) of device paths to a map (`plist dict`) of variable names and their values in `plist multidata` format.

    *Note 1*: Device paths must be provided in canonic string format (e.g. `PciRoot(0x0)/Pci(0x1,0x0)/Pci(0x0,0x0)`).

    *Note 2*: Existing properties will not be changed unless deleted in the `DeviceProperties Delete` section.

2.  `Delete`\
    **Type**: `plist dict`\
    **Description**: Removes device properties from a map (`plist dict`) of device paths to an array (`plist array`) of variable names in `plist string` format.

    *Note*: Currently, existing properties may only exist on firmware with DeviceProperties drivers (e.g. Apple). Hence, there is typically no reason to delete variables unless a new driver has been installed.

## Common Properties

Some known properties include:

- `device-id` User-specified device identifier used for I/O Kit matching. Has 4 byte data type.

- `vendor-id` User-specified vendor identifier used for I/O Kit matching. Has 4 byte data type.

- `AAPL,ig-platform-id` Intel GPU framebuffer identifier used for framebuffer selection on Ivy Bridge and newer. Has 4 byte data type.

- `AAPL,snb-platform-id` Intel GPU framebuffer identifier used for framebuffer selection on Sandy Bridge. Has 4 byte data type.

- `layout-id` Audio layout used for AppleHDA layout selection. Has 4 byte data type.
