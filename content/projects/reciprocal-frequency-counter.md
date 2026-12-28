---
title: "Raspberry Pi Pico Reciprocal Frequency Counter"
weight: 1
category: "non-ai"
github_url: "https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie"
tech:
  - "C/C++ (Pico SDK)"
  - "RP2040 PIO"
  - "KiCad PCB"
  - "Allegro ATS19480 GMR"
image: "/images/projects/rotation_counter_pico_upright.jpg"
image_alt: "Custom KiCad PCB with Raspberry Pi Pico, OLED display, GMR sensor, and gear tooth target"
image_caption: "Custom KiCad carrier board, Pico H, live OLED readout, and Allegro GMR gear-tooth sensor."
description: "Custom KiCad carrier board and C/C++ RP2040 PIO firmware built to measure gear-tooth speed with an Allegro `ATS19480` GMR sensor — done before AI tools, with extensive bench debugging of the PIO timing code."
highlights:
  - "Analog current driver and window comparator translate the 2-terminal GMR sensor into 3.3V GPIO levels straight off 5V USB power (no boost converter)."
  - "Ported and debugged RP2040 PIO reciprocal frequency counting in C/C++ with live OLED display output."
  - "On-board buttons for measurement window, Pico reset, and switching between sensor input and a 50Ω function generator."
detail_label: "Hardware & PIO Notes →"
---

## Background

Since no off-the-shelf development board existed for the **Allegro Microsystems `ATS19480`** (*Large Air Gap, GMR Speed Sensor IC for Gear Tooth Sensing*), I designed a custom **KiCad PCB** around a **Raspberry Pi Pico (RP2040)** and built an RP2040 **PIO reciprocal frequency counter** in C/C++ with an OLED readout.

This project was done before AI coding tools — getting the reciprocal counter solid took a lot of hands-on bench debugging of the RP2040 PIO state machines against both a 50Ω function generator and physical gear teeth.

![Custom KiCad PCB and Raspberry Pi Pico Reciprocal Frequency Counter](/images/projects/rotation_counter_pico_upright.jpg)

## Circuit Board & Front-End

- **KiCad files:** [`kicad_pico_counter_new/`](https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie/tree/master/kicad_pico_counter_new)
- **2-terminal sensor driver & window comparator:** The `ATS19480` reports tooth passing via discrete current states over two wires. A driver and window comparator on the PCB translate those current levels cleanly to 3.3V RP2040 GPIO logic.
- **5V USB powered:** Biased to run directly from the Pico's 5V USB connection without needing a boost converter.
- **Bench controls:** Includes a switch between the GMR sensor and a 50Ω bench input, a measurement-window button, and a hardware reset button for the Pico.

## Firmware & PIO Counter

- **Main C++ source:** [`pico_display_oled/main.cpp`](https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie/blob/master/pico_display_oled/main.cpp)
- Adapted an RP2040 PIO reciprocal-counting concept from MicroPython into C/C++ using the Pico SDK (CMake / CLion), debugged the PIO timing and interrupt synchronization on hardware, and wrote the OLED UI.
- Includes an Ubuntu Pico SDK setup script at [`NOTES/install_raspberry_pico.sh`](https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie/blob/master/NOTES/install_raspberry_pico.sh).
