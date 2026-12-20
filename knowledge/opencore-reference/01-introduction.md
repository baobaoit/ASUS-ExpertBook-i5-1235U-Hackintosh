<!-- Source: OpenCorePkg 1.0.8 Docs/Configuration.tex (same source as Configuration.pdf), converted with pandoc 3.9 -f latex -t gfm. Do not edit by hand; regenerate instead. -->

# Introduction

This document provides information on the format of the [OpenCore](https://github.com/acidanthera/OpenCorePkg) user configuration file used to set up the correct functioning of the macOS operating system. It is to be read as the official clarification of expected OpenCore behaviour. All deviations, if found in published OpenCore releases, shall be considered to be documentation or implementation issues which should be reported via the [Acidanthera Bugtracker](https://github.com/acidanthera/bugtracker). An errata sheet is available in [OpenCorePkg repository](https://github.com/acidanthera/OpenCorePkg/blob/master/Docs/Errata/Errata.pdf).

This document is structured as a specification and is not meant to provide a step-by-step guide to configuring an end-user Board Support Package (BSP). The intended audience of the document is anticipated to be programmers and engineers with a basic understanding of macOS internals and UEFI functionality. For these reasons, this document is available exclusively in English, and all other sources or translations of this document are unofficial and may contain errors.

Third-party articles, utilities, books, and similar, may be more useful for a wider audience as they could provide guide-like material. However, they are subject to their authors’ preferences, misinterpretations of this document, and unavoidable obsolescence. In cases of using such sources, such as [Dortania](https://dortania.github.io)’s [OpenCore Install Guide](https://dortania.github.io/OpenCore-Install-Guide) and [related material](https://dortania.github.io/getting-started), please refer back to this document on every decision made and re-evaluate potential implications.

Please note that regardless of the sources used, users are required to fully understand every OpenCore configuration option, and the principles behind them, before posting issues to the [Acidanthera Bugtracker](https://github.com/acidanthera/bugtracker).

*Note*: Creating this document would not have been possible without the invaluable contributions from other people: Andrey1970, Goldfish64, dakanji, PMheart, and several others, with the full list available in [OpenCorePkg history](https://github.com/acidanthera/OpenCorePkg/commits/master/Docs).

## Generic Terms

- `plist` — Subset of ASCII Property List format written in XML, also know as XML plist format version 1. Uniform Type Identifier (UTI): `com.apple.property-list`. Plists consist of `plist objects`, which are combined to form a hierarchical structure. Due to plist format not being well-defined, all the definitions of this document may only be applied after plist is considered valid by running `plutil -lint`. External references: https://www.apple.com/DTDs/PropertyList-1.0.dtd, `man plutil`.

- `plist type` — plist collections (`plist array`, `plist dictionary`, `plist key`) and primitives (`plist string`, `plist data`, `plist date`, `plist boolean`, `plist integer`, `plist real`).

- `plist object` — definite realisation of `plist type`, which may be interpreted as value.

- `plist array` — array-like collection, conforms to `array`. Consists of zero or more `plist objects`.

- `plist dictionary` — map-like (associative array) collection, conforms to `dict`. Consists of zero or more `plist keys`.

- `plist key` — contains one `plist object` going by the name of `plist key`, conforms to `key`. Consists of printable 7-bit ASCII characters.

- `plist string` — printable 7-bit ASCII string, conforms to `string`.

- `plist data` — base64-encoded blob, conforms to `data`.

- `plist date` — ISO-8601 date, conforms to `date`, unsupported.

- `plist boolean` — logical state object, which is either true (1) or false (0), conforms to `true` and `false`.

- `plist integer` — possibly signed integer number in base 10, conforms to `integer`. Fits in 64-bit unsigned integer in two’s complement representation, unless a smaller signed or unsigned integral type is explicitly mentioned in specific `plist object` description.

- `plist real` — floating point number, conforms to `real`, unsupported.

- `plist multidata` — value cast to data by the implementation. Permits passing `plist string`, in which case the result is represented by a null-terminated sequence of bytes (C string), `plist integer`, in which case the result is represented by *32-bit* little endian sequence of bytes in two’s complement representation, `plist boolean`, in which case the value is one byte: `01` for `true` and `00` for `false`, and `plist data` itself. All other types or larger integers invoke undefined behaviour.
