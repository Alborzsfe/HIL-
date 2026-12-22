# Real-time benchmarks for power electronics

**Alborz Seifaei** · MATLAB / Simulink · Simulink Desktop Real-Time

How reliably can a desktop run predictive power control every **100 µs**? This project measures both the time spent computing each step and the actual spacing between successive timestamps. It covers 12 runnable experiments, from circuit models to finite-control-set direct power control (FCS-DPC).

## Three minutes of timing data

Across three independent 60-second runs, the simulated grid-connected inverter and controller averaged **1.53 µs of computation per step**. Only **4 of 1.8 million** recorded execution times exceeded 100 µs. Yet **221 timestamp intervals** lasted at least 200 µs, including **42** lasting at least 1 ms.

![Peak absolute jitter by second for three runs, showing occasional spikes above one millisecond in every run](timing/timing.png)

Run 2 averaged **9,999.99 Hz** and still recorded a **1.170 ms** interval. Average rate alone would have hidden that event. The logs do not establish its cause or the number of missed deadlines.

[Timing study and data](timing/) · [MATLAB entry point](timing/START_HERE.m) · [Rebuild the figure](timing/plot.py) · [Full experiment guide](REPRODUCE.md)

**HIL readiness.** The desktop kernel runs the plant and controller together. An external controller, physical I/O latency and hard real-time guarantees remain untested.

## Earlier short-run benchmarks

| Experiment | Observation |
| --- | --- |
| Sine wave, 100 µs | Mean timestamp interval: 99.9964 µs; maximum absolute jitter: 4.0131 µs |
| Sine wave, 50 µs | Mean interval: 99.981 µs despite computation taking only a few µs; nominal 20 kHz was not achieved |
| RLC circuit, 100 µs | Maximum absolute jitter reached 237.1155 µs in one run; subsequent runs were lower |
| FCS-DPC, 100 µs | Maximum recorded execution time: 17.4734 µs (without timestamp logging); mean interval: 99.9976 µs (separate timestamp run) |
| Delay compensation | With a simulated one-step delay, active-power RMSE fell 31.46%; reactive-power RMSE fell 50.47% |

These are historical, machine-specific measurements, not guaranteed performance specifications. See [benchmark findings](docs/BENCHMARKS.md) and the [original experiment reports](docs/reports/).

## Experiment catalog

| ID | Model | Source | Report |
| --- | --- | --- | --- |
| 01 | Sine wave (100 µs) | [Model & runner](Test_01_Sine_100us/) | [PDF](docs/reports/test-01-sine-100us.pdf) |
| 02 | Sine wave (50 µs) | Report only | [PDF](docs/reports/test-02-sine-50us.pdf) |
| 03 | RC charging | [Model & runner](Test_03_RC_100us/) | [PDF](docs/reports/test-03-rc.pdf) |
| 04 | RL current | [Model & runner](Test_04_RL_100us/) | [PDF](docs/reports/test-04-rl.pdf) |
| 05 | Series RLC | [Model & runner](Test_05_RLC_100us/) | [PDF](docs/reports/test-05-rlc.pdf) |
| 06 | Buck converter | [Model & runner](Test_06_Buck_100us/) | [PDF](docs/reports/test-06-buck.pdf) |
| 07 | Boost converter | [Model & runner](Test_07_Boost_100us/) | [PDF](docs/reports/test-07-boost.pdf) |
| 08 | Inverting buck-boost | [Model & runner](Test_08_BuckBoost_100us/) | [PDF](docs/reports/test-08-buck-boost.pdf) |
| 09 | Single-phase inverter | [Model & runner](Test_09_Inverter_100us/) | [PDF](docs/reports/test-09-single-phase-inverter.pdf) |
| 10 | Three-phase inverter | [Model & runner](Test_10_ThreePhase_100us/) | [PDF](docs/reports/test-10-three-phase-inverter.pdf) |
| 11 | Three-phase active/reactive power | [Model & runner](Test_11_PQ_100us/) | [PDF](docs/reports/test-11-pq.pdf) |
| 12 | Predictive DPC | [Model & runner](Test_12_DPC_100us/) | [PDF](docs/reports/test-12-fcs-dpc.pdf) |
| 13 | DPC delay compensation | [Model & runner](Test_13_DPC_Delay_100us/) | [PDF](docs/reports/test-13-fcs-dpc-delay.pdf) |

## How it works

The same model is evaluated in three execution modes.

```mermaid
flowchart LR
    A["Experiment model"] --> B["Offline simulation"]
    A --> C["Desktop Real-Time"]
    A --> D["Real-time + timestamps"]
    B --> E["Numerical comparison"]
    C --> F["Execution-time analysis"]
    D --> G["Timestamp and jitter analysis"]
    E --> H["Reports and plots"]
    F --> H
    G --> H
```

The standard experiment has a nominal 100 µs step (10 kHz) and spans 100 ms of model time, yielding 1,001 samples and 1,000 intervals. Model-time results and wall-clock timing are evaluated separately.

## Getting started

Reference environment: MATLAB R2024b, Simulink, 64-bit Windows. Real-time execution additionally needs Simulink Desktop Real-Time, its installed kernel, Simulink Coder and working `sldrt.tlc` build support. Tests 12–13 use MATLAB Function blocks and the Stateflow API.

Open the repository root in MATLAB. Start with offline simulation:

```matlab
reports = run_all('offline');
```

Run selected tests with real-time and timestamp capture:

```matlab
reports = run_all('all', [12 13]);
```

Each test is self-contained with an entry point and three model templates. The launcher runs sequentially. Do not execute templates directly. Read the [reproduction guide](REPRODUCE.md) before executing the real-time kernel.

Generated output includes MAT files, CSV samples, timing statistics, plots and report packages. It is intentionally excluded from version control.

## Limitations and next steps

- Repeat the 60-second study under controlled load and extend continuous capture beyond one minute.
- Measure deadline misses and input/output latency independently rather than inferring them from average execution time.
- Compare offline and real-time responses at finer time steps and against an independent reference model.
- Connect an external controller with appropriate electrical interfaces and verify end-to-end closed-loop timing.
- The 50 µs experiment is report-only; an executable runner was not included.

## Repository verification

The source package was checked for the presence and integrity of the supplied MATLAB entry points and Simulink model archives. Run `python tools/check_package.py` for the static package check. The timing study includes hardware-hosted desktop kernel measurements supplied by the maintainer. The PDFs are preserved historical artifacts and may retain their original package branding.

See [reproducibility and attribution notes](docs/BENCHMARKS.md).
