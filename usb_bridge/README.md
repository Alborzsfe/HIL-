# STM32 controller interface — software verification

This module prepares the interface between Simulink and an external controller. The two-rate averaged Buck plant is **simulated**. No live converter, physical USB communication, MCU firmware execution or physical CHIL timing has been measured.

## Protocol

A fixed 20-byte little-endian frame: `A5 5A | type:u8 | version:u8 | sequence:u16 | x:i32 | y:i32 | z:i32 | CRC16:u16`. CRC-16/CCITT-FALSE covers the preceding 18 bytes. Golden frame: `A55A01012A000A0000002EFBFFFF000000808612`.

| Request | Inputs | Response |
|---|---|---|
| 1 — echo | signed integer x, optional payload y/z | x × 2, echo y/z |
| 2 — PI | voltage mV, current mA, reference mV | duty cycle in ppm |
| 3 — reset | zeros | reset acknowledgment |

The parser rejects damaged frames and resynchronizes. PI requests reject out-of-range values and stale sequence numbers; duplicate requests return the cached response and don't integrate twice. The controller implements feedforward, proportional/integral correction, duty saturation and conditional anti-windup.

## Verified host evidence (29 Dec 2026)

- 1,000 C exchanges and 1,000 MATLAB encoded request/response pairs; CRC, signed values, fragmented/concatenated streams and corrupted-frame recovery.
- 2,000 C saturation checks; sequence rollover/duplicate/stale/reset checks.
- Freestanding Cortex-M4 cross-compilation of the portable C object passed (`-mcpu=cortex-m4 -mthumb -mfpu=fpv4-sp-d16 -mfloat-abi=hard`); this was not a complete HAL firmware build.
- 101 Simulink mock echo samples, all yielding 20 with a valid flag.
- Simulink mock Buck loop: 20,001 plant samples, 201 control samples, reference ramp, 12.8452 V peak; final 100 ms max error 0.288 mV.
- Independent C replay of the actual 201 control instants: max absolute duty difference **0 ppm** on the tested MSVC build. The portable runner accepts ≤1 ppm per sample.
- Ramp model solver comparison: max error between RK4 and exact matrix-exponential update was 22.16 µV voltage and 14.98 µA current. The step-reference trial produced a 35.553 V peak; the ramp is not a safety certification.

See [data provenance and metrics](data/README.md).

## Reproduce

From repository root, `python usb_bridge/run_host_tests.py`. Use gcc/clang or Visual Studio Developer Command Prompt; it compiles and executes the original C fixtures using a temporary directory, including the recorded Simulink samples.

In MATLAB R2024b + Simulink, change current folder to `usb_bridge`:

```matlab
validate_protocol
validate_buck_mock
validate_buck_ramp
build_usb_demo('mock')
build_buck_usb('mock')
```

These generate fresh local `.slx` models and CSVs. The archived results in `data/` are separate from newly generated files.

## Prepared lab integration: F401RCT6 + FT232

For the proposed Black Pill board, confirm actual MCU marking and exposed pins first. Use an FT232 Type-C USB-to-UART module with confirmed 3.3 V logic. Connect TXD to PA10 (USART1 RX), RXD to PA9 (USART1 TX), and GND to GND; leave VCC disconnected and power board via its documented input. Use CubeMX/CubeIDE, USART1 asynchronous, PA9/PA10 AF7, 115200 baud, 8N1, no hardware flow control. Generate project for actual MCU, add `hil_protocol.c/.h` and `blackpill_f401rc_usart1_adapter.c`, call `hil_uart_init()` after `MX_USART1_UART_Init()` and `hil_uart_poll()` in the main loop. Build/program via verified SWD or bootloader procedure. The supplied adapter requires generated STM32F4 HAL and has not been linked or flashed. Do not connect real power-stage equipment for the initial experiment.

```matlab
serialportlist("available")
build_usb_demo('serial','COM5',115200)
% replace COM5; run Echo, expected [20,1,host_RTT_ms]
% stop model and free port before benchmark:
T=hil_usb_bench("COM5",115200,1000,0.010,0.008);
build_buck_usb('serial','COM5',115200)
```

First measure echo RTT, valid responses, CRC rejects, unmatched frames and timeouts. Missing a valid reply before timeout is not proof of packet loss. RTT is end-to-end host/USB/UART/MCU round-trip time, not one-way latency. At 115200 8N1, 40 bytes need a minimum 3.47 ms on the UART wire alone. Start at 10 ms and separately evaluate faster links for sub-millisecond control. Simulink Normal pacing is best effort; hold last valid duty only in the simulated plant. The 100 µs plant integration is separate from the 10 ms PI period.

Official references: [STM32F401RC datasheet](https://www.st.com/resource/en/datasheet/stm32f401rc.pdf), [ST AN2606 bootloader](https://www.st.com/resource/en/application_note/an2606-stm32-microcontroller-system-memory-boot-mode-stmicroelectronics.pdf), [FT232R VCCIO](https://www.ftdichip.com/Support/Documents/DataSheets/ICs/DS_FT232R_V212.pdf), [MathWorks serial communication](https://www.mathworks.com/help/instrument/direct-interface-communication-in-simulink.html).
