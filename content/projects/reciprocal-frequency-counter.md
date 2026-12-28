---
title: "Raspberry Pi Pico Reciprocal Frequency Counter"
weight: 1
category: "non-ai"
github_url: "https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie"
tech:
  - "C/C++ (Pico SDK)"
  - "RP2040 PIO (3 State Machines)"
  - "KiCad Schematic & PCB"
  - "Allegro ATS19480 GMR"
  - "Analog Window Comparator"
image: "/images/projects/rotation_counter_pico_upright.jpg"
image_alt: "Custom KiCad PCB with Raspberry Pi Pico, OLED display showing 0.512987 Hz from 2 pulses, GMR sensor, and gear tooth target"
image_caption: "Custom KiCad carrier PCB, Pico H, live OLED readout (resolving 0.512987 Hz from just 2 gear-tooth pulses), and Allegro GMR sensor."
description: "End-to-end hardware and C/C++ firmware build combining a custom KiCad sensor PCB with a three-state-machine RP2040 PIO reciprocal frequency counter — achieving multi-digit precision across a huge dynamic range from sub-Hertz gear-tooth rotation up to bench-generator frequencies."
highlights:
  - "True reciprocal counting (synchronizing the hardware gate to exact input signal edges rather than a blind fixed clock window) eliminates ±1-count error and delivers 6–8 digits of resolution from sub-Hertz speeds (e.g. `0.512987 Hz` in 2 pulses) up into MHz signals."
  - "Three lockstep RP2040 PIO state machines (`gate`, `clock_count`, `pulse_count`) coordinate via hardware side-set pins and internal PIO IRQs for deterministic, cycle-accurate gating with zero CPU interrupt jitter."
  - "Custom KiCad PCB with a 2-terminal current driver and analog window comparator for an Allegro `ATS19480` GMR gear-tooth sensor (running directly off 5V USB power with no boost converter), plus a switchable 50Ω bench input and I2C OLED UI."
detail_label: "Architecture, PIO & PCB Details →"
---

## Overview

I designed and built this instrument — schematic, custom **KiCad PCB**, analog sensor front-end, **RP2040 PIO** assembly state machines, and **C/C++ (Pico SDK)** firmware — before AI coding tools existed, to measure rotational gear-tooth speed with an **Allegro Microsystems `ATS19480`** (*Large Air Gap, GMR Speed Sensor IC*) as well as general bench signals.

Because no development board existed for the `ATS19480`, I laid out a dedicated carrier board around a **Raspberry Pi Pico** and implemented a full **hardware-gated reciprocal frequency counter** using the RP2040's Programmable I/O (`PIO`) subsystem, spending extensive bench time debugging the multi-state-machine PIO timing, pin handshaking, and analog front-end against a 50Ω function generator and physical gear teeth.

![Custom KiCad PCB and Raspberry Pi Pico Reciprocal Frequency Counter](/images/projects/rotation_counter_pico_upright.jpg)

---

## What Is a Reciprocal Frequency Counter (and Why the Huge Dynamic Range)?

A **conventional (direct-gated) frequency counter** opens a fixed time window — say, exactly `1.000 s` — and counts how many integer input pulses arrive during that second:

- At **10 MHz**, counting pulses for 1 second gives `10,000,000 ± 1` counts (~7 digits of precision).
- At **slow mechanical speeds** — like a gear tooth passing a sensor a couple of times per second — a conventional 1-second counter only sees `0`, `1`, or `2` pulses. That `±1 count` quantization error makes a `0.51 Hz` signal jump wildly between `0 Hz` and `1 Hz` unless you wait **thousands of seconds** for a single reading.

A **reciprocal frequency counter** solves this across the entire frequency spectrum by **synchronizing the measurement gate to exact rising edges of the input signal itself**:

1. You select a minimum nominal gate window (`10 ms`, `20 ms`, `100 ms`, `500 ms`, or `1 s`).
2. When a measurement starts, the hardware **waits for an exact rising edge of the input signal** to open the gate.
3. Once the nominal gate time has elapsed, the gate **does not slam shut mid-cycle** — it stays open until the **next exact rising edge of the input signal**.
4. Across that exact integer number of input periods (`N_input`), a fast reference counter simultaneously counts `125 MHz` system clock ticks (`N_clk`), and frequency is computed from the ratio:

```text
frequency = N_input * (f_ref / N_clk)      # f_ref ≈ 125,000,208.6 Hz (calibrated)
```

### Why That Gives Massive Dynamic Range

Because the gate opens and closes on exact input edges, **there is zero `±1` input-pulse fractional error** regardless of how low or high the input frequency is. Every measurement automatically gets the full timing resolution of the `125 MHz` reference clock across the entire gate window:

- **Sub-Hertz mechanical signals:** You can see this live on the OLED screen in the photo above — with just **`Input Count: 2`** pulses over **`Clock Count: 487342258`** ticks (~3.9 seconds), the counter resolves **`0.512987 Hz`** cleanly to 6 digits in a single cycle.
- **High-frequency bench signals:** Switch over to the 50Ω function-generator input and the exact same hardware counts thousands or millions of input cycles against hundreds of millions of `125 MHz` clock ticks — maintaining **constant multi-digit precision across many orders of magnitude of dynamic range** without range-switching prescalers or long gate delays.

---

## Why RP2040 PIO Was Such a Good Fit

Trying to build a reciprocal counter in normal microcontroller C interrupt handlers (`ISR`s) hits an immediate wall: CPU interrupt latency, bus contention, and variable branch timing introduce multi-cycle jitter, and high input frequencies quickly saturate software interrupts. Standard MCU hardware timer peripherals can count edges or capture single timestamps, but rarely let you wire custom multi-counter edge-synchronized gating logic in hardware without an external FPGA or CPLD.

The RP2040's **Programmable I/O (`PIO`)** blocks act like tiny, deterministic, single-cycle (`8 ns` at `125 MHz`) hardware state machines that run **completely independently of the ARM Cortex-M0+ CPU cores**.

In [`pico_display_oled/count.pio`](https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie/blob/master/pico_display_oled/count.pio), I coordinated **three concurrent PIO state machines** running in lockstep inside `pio0`:

1. **`gate` (State Machine 0):** Loads the target gate duration (`10 ms` to `1 s` in `125 MHz` ticks), waits for a clean `0 → 1` rising edge on the input pin (`GPIO 5`), drives the hardware gate pin (`GPIO 4`) low via `side_set` for the target countdown, then waits for the **next** `0 → 1` rising edge on `GPIO 5` before driving the gate high and raising `PIO0_IRQ_0`.
2. **`pulse_count` (State Machine 2):** Watches the hardware gate pin (`GPIO 4`), counts every rising edge of the input signal (`GPIO 5`) while the gate is active, and the cycle it detects the gate close, uses `side_set` to assert a dedicated hardware stop-handshake pin (`GPIO 3`) and pushes the exact 32-bit pulse count to its RX FIFO.
3. **`clock_count` (State Machine 1):** Starts counting `125 MHz` reference cycles on the falling edge of the gate pin (`GPIO 4`) in a tight deterministic 2-cycle loop (`16 ns` granularity) until `pulse_count` raises the `GPIO 3` stop pin (`jmp pin, output`), then pushes the exact 32-bit reference clock count to its RX FIFO.

Internal PIO interrupt flags (`irq wait 0`, `wait 1 irq 4`, `wait 1 irq 5`) synchronize all three state machines at the end of every measurement so none of them re-arm out of order. The ARM CPU takes **zero interrupts while the gate is open** — it only wakes up once the completed 32-bit `clock_count` and `pulse_count` words are sitting in the PIO FIFOs, leaving the CPU completely free to run the floating-point reciprocal calculation, handle button debouncing, and update the `128×64` I2C OLED display (`400 kHz` I2C) in [`main.cpp`](https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie/blob/master/pico_display_oled/main.cpp).

---

## Custom KiCad PCB & Analog GMR Sensor Front-End

- **KiCad Schematic & Layout:** [`kicad_pico_counter_new/`](https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie/tree/master/kicad_pico_counter_new)
- **2-Terminal Current-Loop Driver & Window Comparator:** The Allegro `ATS19480` GMR gear-tooth sensor is a 2-wire current-modulating sensor rather than a voltage-output IC. I designed an on-board current driver and **analog window comparator** to convert its discrete current states cleanly into crisp `3.3V` logic edges for the RP2040 PIO input.
- **Single 5V USB Supply (No Boost Converter):** Biased the analog front-end so the GMR sensor and comparator operate directly from the Pico's `5V` USB rail without requiring an external boost converter.
- **Dual Input Path & Bench Controls:**
  - **Sensor vs. 50Ω Function Generator Toggle:** Front-panel button (`EXT50_EN_PIN`) switches between the GMR gear-tooth analog front-end and a **50Ω terminated input** for direct bench testing and calibration against a signal generator, updating the OLED status line (`Sensor` vs. `50 Ohm`) live.
  - **Selectable Gate Windows:** Supports `10 ms`, `20 ms`, `100 ms`, `500 ms`, and `1 s` nominal gate windows (shown along the highlighted bar on the OLED display).
  - **Hardware Reset Button:** Adds the dedicated `RUN`/reset pushbutton missing from stock Raspberry Pi Pico boards.

## Source Files

- **Repository:** [github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie](https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie)
- **PIO State Machines (`count.pio`):** [pico_display_oled/count.pio](https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie/blob/master/pico_display_oled/count.pio)
- **C++ Firmware & OLED UI (`main.cpp`):** [pico_display_oled/main.cpp](https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie/blob/master/pico_display_oled/main.cpp)
- **KiCad Hardware Design:** [kicad_pico_counter_new/](https://github.com/earthtoernie/reciprocal_frequency_counter_earthtoernie/tree/master/kicad_pico_counter_new)
