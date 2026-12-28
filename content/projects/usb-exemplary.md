---
title: "usb_exemplary — JavaFX GUI Shell for Custom USB Sensors & Devices (WIP)"
weight: 2
category: "non-ai"
github_url: "https://github.com/earthtoernie/usb_exemplary"
tech:
  - "Java (JPMS)"
  - "JavaFX"
  - "Gradle"
  - "usb4java / Native USB JNI"
  - "SQLite"
description: "Work-in-progress Java + JavaFX GUI \"shell\" for connecting custom USB sensors and devices that need native USB driver access — built by hand before AI tools to get native USB libraries working cleanly with the Java Module System (`JPMS`) and learn Gradle in depth."
highlights:
  - "Goal: a reusable desktop GUI shell for plugging in custom USB sensors/devices via native USB drivers (`libusb` / `usb4java`) from Java."
  - "Uses Gradle artifact transforms and `ModuleLayer` wiring to integrate legacy `usb4java` and its Maven Central native JNI binaries (`Linux x86_64`, `Raspberry Pi`, `Windows`) into modern Java modules."
  - "Builds an embedded SQLite USB ID database from `linux-usb.org/usb.ids` during the Gradle build (`-PskipUsbDownload=true` for offline builds), with shared multi-module test logging via `buildSrc`."
detail_label: "Project Notes →"
---

## Overview & Goal (Work in Progress)

`usb_exemplary` is an ongoing **work in progress** started by hand before AI coding tools. The goal was to build a reusable JavaFX **GUI "shell"** for connecting custom USB sensors and hardware devices — specifically devices that require a native USB driver (`libusb` via `usb4java`) — while integrating that native layer cleanly into Java, getting everything working properly with the **Java Platform Module System (JPMS)**, and learning **Gradle** deeply along the way.

Most of the work so far has focused on the module-system plumbing, multi-platform native JNI packaging, and Gradle build mechanics needed to support that GUI shell cleanly.

## Highlights

### Integrating Native USB Drivers with the Java Module System
[`usb4java`](https://github.com/usb4java/usb4java) wraps `libusb` for low-level USB device access, but predates Java modules and ships platform-specific native JNI libraries (`libusb4java.so` / `.dll`) in separate Maven Central artifacts. Using Gradle artifact transforms and explicit `ModuleLayer` resource wiring, the build integrates those native binaries into proper JPMS modules that run on **Linux (`x86_64`)**, **Raspberry Pi**, and **Windows**.

### Build-Time SQLite `usb.ids` Database (`usbDb`)
As another Gradle exercise, the `usbDb` subproject downloads the plain-text USB vendor/product registry from `linux-usb.org/usb.ids` and compiles an embedded **SQLite** database (`usbids.db`) during the build:

```bash
# Run the JavaFX GUI shell
./gradlew run

# Build offline without downloading linux-usb.org/usb.ids
./gradlew clean build -PskipUsbDownload=true
```

### Shared Multi-Module Test Logging & Linux `udev` Rules
- Centralizes `logback-test.xml` inside `buildSrc/src/main/resources` and wires it into each subproject's `processTestResources` output automatically.
- Includes reference Linux `udev` rules (`/etc/udev/rules.d/90-myusb.rules`) for granting non-root access to custom USB vendor/product IDs.
