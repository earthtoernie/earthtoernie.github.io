---
title: "Reciprocal Frequency Counter for Raspberry Pi Pico (+ Custom KiCad PCB)"
weight: 1
category: "non-ai"
era_label: "Pre-AI Project (Hand-Built):"
era_note: "Done before AI tools — designed the KiCad PCB and analog comparator by hand and spent extensive time on the bench debugging the RP2040 PIO timing code."
github_url: "https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie"
tech:
  - "C / C++ (Pico SDK)"
  - "RP2040 PIO"
  - "KiCad Custom PCB"
  - "Allegro ATS19480 GMR Sensor"
  - "Analog Window Comparator"
  - "OLED Display"
image: "/images/projects/rotation_counter_pico.jpg"
image_alt: "Custom KiCad PCB with Raspberry Pi Pico, OLED display, input buttons, and sensor front-end"
image_caption: "Assembled custom KiCad carrier PCB with Raspberry Pi Pico, OLED readout, and GMR sensor front-end."
description: "Hardware and firmware project combining a custom KiCad carrier board, an Allegro ATS19480 GMR gear-tooth speed sensor front-end, and an RP2040 PIO reciprocal frequency counter in C/C++."
highlights:
  - "**Extensive hands-on RP2040 PIO debugging:** Adapted PIO reciprocal-counting state machines from MicroPython into C/C++ (`pico_display_oled/main.cpp`) and debugged the PIO timing, interrupts, and OLED readout directly on hardware."
  - "**Custom KiCad PCB & analog front-end:** Drives a 2-terminal **Allegro `ATS19480`** large-air-gap GMR gear-tooth speed sensor and translates discrete current states to 3.3V Pico GPIO using a window comparator."
  - "**Runs straight off 5V USB power:** Biased so the 2-terminal current-loop sensor runs from the 5V USB supply with **no extra boost converter** needed."
  - "**Bench controls:** Physical buttons for measurement window size, Pico reset, and toggling between the GMR sensor input and a **50Ω function generator** source."
detail_label: "Read Hardware & PIO Notes →"
---

## Overview

**Repository:** [https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie](https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie)

This was a pre-AI project I built to measure gear-tooth rotational speed using an **Allegro Microsystems `ATS19480`** (*Large Air Gap, GMR Speed Sensor IC for Gear Tooth Sensing*). Since no off-the-shelf development board existed for that part, I designed a custom **KiCad PCB** around a **Raspberry Pi Pico (RP2040)**, built the analog sensor front-end, and spent extensive bench time debugging the **RP2040 PIO** reciprocal frequency counter firmware in C/C++.

![Custom KiCad PCB and Raspberry Pi Pico Reciprocal Frequency Counter](/images/projects/rotation_counter_pico.jpg)

## Hardware & Circuit Board Design

- **KiCad Board Files:** [`kicad_pico_counter_new/`](https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie/tree/master/kicad_pico_counter_new)
- **2-Terminal Current Sensor Driver + Window Comparator:** The Allegro `ATS19480` is a 2-terminal device that signals gear teeth via discrete current levels rather than logic voltages. The board implements a current driver and **window comparator** to translate those discrete current states cleanly into **3.3V logic** compatible with RP2040 GPIO pins.
- **Single 5V USB Supply (No Boost Converter):** Designed so the entire sensor front-end runs straight off the Pico's 5V USB supply without needing an external boost converter.
- **Physical Bench Controls:**
  - **Input selector switch:** Toggle between the GMR gear-tooth sensor driver and a **50Ω bench input** (for testing directly against a function generator).
  - **Window-size button:** Adjusts the reciprocal counter measurement window on the fly.
  - **Reset button:** Adds the hardware reset button the original Pico board left off.

## Firmware & RP2040 PIO Debugging

- **Main Counter Firmware:** [`pico_display_oled/main.cpp`](https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie/blob/master/pico_display_oled/main.cpp)
- Uses the RP2040's **Programmable I/O (PIO)** state machines for high-resolution reciprocal period and frequency measurement. Starting from a Raspberry Pi forum MicroPython PIO concept, I translated and modified the PIO setup into C/C++, debugged the PIO state-machine synchronization and edge cases extensively against a 50Ω function generator and real gear-tooth signals, and wrote the C++ OLED display interface.
- Built with the official **Raspberry Pi Pico C/C++ SDK** and CMake (`CLion` friendly), with an Ubuntu SDK setup script included at [`NOTES/install_raspberry_pico.sh`](https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie/blob/master/NOTES/install_raspberry_pico.sh).

## Links

- **GitHub Repository:** [https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie](https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie)
- **Counter Firmware (`main.cpp`):** [pico_display_oled/main.cpp](https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie/blob/master/pico_display_oled/main.cpp)
- **KiCad PCB Project:** [kicad_pico_counter_new](https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie/tree/master/kicad_pico_counter_new)
