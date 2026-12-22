# Benchmark findings and scope

## Measurement definitions

- **Nominal step:** configured fixed simulation step.
- **Execution time:** recorded time used to execute a preceding model step.
- **Timestamp interval:** difference between consecutive wall-clock timestamps.
- **Jitter:** timestamp interval minus nominal step.
- **RMSE:** root mean squared tracking error.

Execution time alone cannot demonstrate that the real-time target met a deadline. An average timestamp interval can also conceal large individual timing deviations.

## Evidence

| Metric | Archived result | Evidence |
| --- | --- | --- |
| Sine, 100 µs: mean interval | 99.9964 µs | [Test 01](reports/test-01-sine-100us.pdf) |
| Sine, 100 µs: maximum absolute jitter | 4.0131 µs | Test 01 |
| Sine, 50 µs: mean interval | 99.981 µs | [Test 02](reports/test-02-sine-50us.pdf) |
| Sine, 50 µs: max execution time, no timestamp run | 3.428 µs | Test 02 |
| Sine, 50 µs: max execution time, timestamp run | 2.931 µs | Test 02 |
| RLC: maximum absolute jitter across reported runs | 237.1155 µs | [Test 05](reports/test-05-rlc.pdf) |
| FCS-DPC: maximum execution time, no timestamp run | 17.4734 µs | [Test 12](reports/test-12-fcs-dpc.pdf) |
| FCS-DPC: maximum execution time, timestamp run | 5.0439 µs | Test 12 |
| FCS-DPC: mean timestamp interval | 99.9976 µs | Test 12 |
| FCS-DPC: maximum absolute jitter | 16.1569 µs | Test 12 |

The 50 µs experiment covered approximately 100 ms of model time in 200 ms of wall-clock time. This indicates a scheduling/timing bottleneck in the tested environment (Windows 11/System/Hyper-V), not a universal 100 µs limit. The RLC outlier is intentionally retained rather than reporting only successful retries.

## Delay compensation (Test 13)

A one-sample delay was introduced in the simulated switching command path. The historical report compares an instantaneous baseline, a delayed controller without compensation, and a delayed controller with prediction-based compensation.

| Full-run tracking RMSE | Instantaneous | Delayed | Compensated | Improvement vs delayed |
| --- | ---: | ---: | ---: | ---: |
| Active power (W) | 0.07790 | 0.12033 | 0.08247 | 31.46% |
| Reactive power (var) | 0.06314 | 0.12688 | 0.06285 | 50.47% |

Source: [Test 13 report](reports/test-13-fcs-dpc-delay.pdf). The delay is modeled, not a measured physical communication delay. These are not validation results for a separate, unpublished DPC algorithm.

## Reproducibility and provenance

The repository contains the HIL-oriented real-time benchmark suite supplied for publication by its maintainer, Alborz Seifaei. The original source package used the label “Farhood DPC”; the repository and runner now use “Alborz HIL Lab” as a project label. The original PDF reports remain unmodified to retain the historical evidence. No claim of sole authorship or independent experimental replication is made by this curation.

Static checks confirmed 12 local test entry points, one suite launcher and 36 valid SLX archives. Fresh real-time experiments require the reference MATLAB toolchain and compatible target configuration.

Separate unpublished article materials and unrelated archives have been excluded. No new reuse license has been assigned.
