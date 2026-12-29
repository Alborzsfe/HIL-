# Stage 7 — timing recovery experiments (29 December 2026)

The same desktop predictive-DPC timing runner was used on a Windows/MATLAB R2024b host with a target 100 µs period. These are separate from the new Buck communication mock and from the three earlier 60 s runs; no real STM32 or link was involved.

| Capture | Intervals | Mean period (µs) | P99 abs jitter (µs) | Max abs jitter (µs) | Max compute (µs) | Compute >100 µs | Timestamp gaps ≥200 µs |
|---|---:|---:|---:|---:|---:|---:|---:|
| 1 s pilot | 10,000 | 99.989 | 5.826 | 18.745 | 19.298 | 0 | 0 |
| 10 s recovery, no artificial load | 100,000 | 100.000 | 3.030 | 196.687 | 132.312 | 1 | 15 |
| 10 s recovery, one load worker | 100,000 | 100.016 | 2.701 | 1,053.122 | 19.759 | 0 | 5 |

The highest absolute jitter in the loaded run corresponds to an interval of approximately 1.153 ms. Mean rate alone is not a guarantee of deadline compliance. The 10 s captures do not establish a causal effect of load; they are two individual runs, not a statistically controlled comparison.

**Failure and recovery.** An attempted continuous 600 s capture built the model but ended in an External Mode timeout with zero of three requested logged variables. A 120 s diagnostic and a planned 3 × 60 s controlled-load run could not start because the real-time executable/timer from that attempt remained active. After all MATLAB processes owned by the experiment ended, the orphaned job was cleared and the kernel returned to zero executables and zero timers. The two shorter recovery captures then completed with valid logs. The 600 s result is a capture failure, not proof of a missed deadline or computational failure.

For the loaded recovery run, a single Python worker targeted 70% duty on one logical CPU. Average worker CPU time / wall time was 60.87% for the overall worker lifetime (including model build); it is not overall system utilization or a measured per-capture load percentage.

Data: [run summaries](stage7_summary.csv), per-second windows, and [worker log](recovery_load.csv). Original local directories and raw workspace dumps are omitted. Use [the existing timing runner](../run_stability.m) and read [timing requirements](../README.md); e.g. in MATLAB with idle kernel `run_stability(10,1,'recovery_10s')`. On a different computer timing will vary. Avoid repeating a long capture if the kernel or logging becomes unresponsive; preserve partial/failure logs.
