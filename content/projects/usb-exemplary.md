---
title: "usb_exemplary — Custom USB Hardware in JavaFX & Modern Java Modules"
weight: 2
category: "non-ai"
era_label: "Pre-AI Project (Hand-Built):"
era_note: "Built before AI coding tools — worked through Java ModuleLayer internals, legacy usb4java JNI packaging, and Gradle artifact transforms by hand."
github_url: "https://github.com/earthtoernie/usb_exemplary"
tech:
  - "Java (JPMS Modules)"
  - "JavaFX"
  - "Gradle (Artifact Transforms)"
  - "usb4java / JNI"
  - "SQLite (usb.ids)"
  - "Linux / Raspberry Pi / Windows"
description: "Multi-module Java & JavaFX desktop project for talking to custom USB devices — pushing Gradle and the Java Module System to wrap legacy native JNI libraries and build a local SQLite USB ID database."
highlights:
  - "**Shoehorned `usb4java` into modern Java modules (JPMS):** Used Gradle artifact transforms and module-layer wiring to package legacy `libusb4java` native JNI binaries straight from Maven Central."
  - "**Cross-platform native USB support:** Tested across **Linux (`x86_64`)**, **Raspberry Pi**, and **Windows** from a single universal Gradle build."
  - "**Build-time SQLite `usb.ids` database:** Automated Gradle `usbDb` task downloads `linux-usb.org/usb.ids` and compiles a local `usbids.db` SQLite database (with `-PskipUsbDownload=true` for offline/CI builds)."
  - "**Shared multi-project test configuration:** Centralized `logback-test.xml` injected from `buildSrc` across all subprojects without duplicating test resources."
detail_label: "Read Project Notes →"
---

## Overview

**Repository:** [https://github.com/earthtoernie/usb_exemplary](https://github.com/earthtoernie/usb_exemplary)

**`usb_exemplary`** was started before AI coding tools as a hands-on Java + JavaFX desktop project for interacting with custom USB hardware devices — and turned into a deep dive into **Java packaging, the Java Platform Module System (JPMS), native JNI library loading, and Gradle build engineering**.

## Key Engineering Highlights

### 1. Making Legacy `usb4java` + Native JNI Libraries Work with Java Modules
[`usb4java`](https://github.com/usb4java/usb4java) predates the Java module system and ships platform-specific native JNI shared libraries (`libusb4java.so` / `.dll`) inside separate artifacts on Maven Central (`org.usb4java:libusb4java:1.3.0`).

Using Gradle's artifact transform APIs and explicit `ModuleLayer` / `opens` configuration, this build repackages those native binaries into proper JPMS modules so they load cleanly across:
- **Linux (`x86_64`)**
- **Raspberry Pi (ARM)**
- **Windows**

### 2. Automated Build-Time SQLite USB ID Database (`usbDb`)
During the build, the `usbDb` subproject downloads the canonical plain-text USB vendor/device registry from `http://www.linux-usb.org/usb.ids` and compiles it into an embedded **SQLite** database (`usbids.db`) bundled with the app.

For offline work or CI environments where remote downloads aren't wanted, the download step can be skipped cleanly with a Gradle property:

```bash
# Run the JavaFX application
./gradlew run

# Full clean build while skipping remote linux-usb.org download
./gradlew clean build -PskipUsbDownload=true
```

### 3. Shared Multi-Module Test Logging & Linux `udev` Notes
- **Centralized test logging:** A single `logback-test.xml` in `buildSrc/src/main/resources` is wired into every subproject's `processTestResources` output automatically (while still letting individual modules override it locally when needed).
- **Linux device permissions:** Includes reference `udev` rules (`/etc/udev/rules.d/90-myusb.rules`) for granting non-root user access (`GROUP="dialout", MODE="664"`) to custom USB vendor/product IDs.

## Links

- **GitHub Repository:** [https://github.com/earthtoernie/usb_exemplary](https://github.com/earthtoernie/usb_exemplary)
- **README on GitHub:** [usb_exemplary/blob/master/README.md](https://github.com/earthtoernie/usb_exemplary/blob/master/README.md)
