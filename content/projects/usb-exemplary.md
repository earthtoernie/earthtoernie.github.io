---
title: "usb_exemplary — Custom USB in JavaFX & Modern Java Modules"
weight: 2
category: "non-ai"
github_url: "https://github.com/earthtoernie/usb_exemplary"
tech:
  - "Java (JPMS)"
  - "JavaFX"
  - "Gradle Transforms"
  - "usb4java JNI"
  - "SQLite"
description: "Multi-module Java + JavaFX project for talking to custom USB hardware — built by hand before AI coding tools while digging deep into Gradle and the Java Module System (`JPMS`)."
highlights:
  - "Uses Gradle artifact transforms and `ModuleLayer` wiring to package legacy `usb4java` and its Maven Central native JNI binaries (`Linux x86_64`, `Raspberry Pi`, `Windows`) into proper Java modules."
  - "Downloads `linux-usb.org/usb.ids` during the Gradle build to compile an embedded SQLite USB ID database (`-PskipUsbDownload=true` for offline builds)."
  - "Injects shared `logback-test.xml` test configuration from `buildSrc` across subprojects without duplicating files."
detail_label: "Project Notes →"
---

## Overview

`usb_exemplary` started before AI coding tools as a Java + JavaFX desktop app for experimenting with custom USB devices, and turned into an in-depth exploration of **Java packaging, the Java Platform Module System (JPMS), native JNI loading, and Gradle build customization**.

## Highlights

### Legacy `usb4java` + Native JNI Inside Java Modules
[`usb4java`](https://github.com/usb4java/usb4java) predates Java modules and ships platform-specific native JNI libraries (`libusb4java.so` / `.dll`) in separate Maven Central artifacts. Using Gradle artifact transforms and explicit module-layer resource exports, the build packages those native binaries cleanly for **Linux (`x86_64`)**, **Raspberry Pi**, and **Windows**.

### Build-Time SQLite `usb.ids` Database (`usbDb`)
The `usbDb` module pulls the plain-text USB vendor/product list from `linux-usb.org/usb.ids` and builds a local **SQLite** database (`usbids.db`) during compilation:

```bash
# Run the JavaFX application
./gradlew run

# Build offline without downloading linux-usb.org/usb.ids
./gradlew clean build -PskipUsbDownload=true
```

### Shared Test Logging & Linux `udev` Rules
- Centralizes `logback-test.xml` inside `buildSrc/src/main/resources` and wires it into each subproject's `processTestResources` task automatically.
- Documents Linux `udev` rules (`/etc/udev/rules.d/90-myusb.rules`) for non-root access to custom USB vendor/product IDs.
