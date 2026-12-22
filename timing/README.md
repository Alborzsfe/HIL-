# Test 12 · Timing stability of predictive power control

The controller evaluates eight switching states at each 100 µs step. The plant models a three-phase inverter connected to an ideal 50 Hz grid. The reference changes occur in the first 60 ms, so the test primarily measures steady operation. The desktop runs both sides of the simulated loop.

| Run | Mean rate (Hz) | P99 absolute jitter (µs) | Longest interval (µs) | Intervals ≥200 µs | Intervals ≥1 ms | Compute >100 µs |
|---|---:|---:|---:|---:|---:|---:|
| 1 | 9,993.71 | 4.96 | 1,179.08 | 112 | 29 | 2 |
| 2 | 9,999.99 | 2.65 | 1,169.62 | 37 | 2 | 1 |
| 3 | 9,997.93 | 2.31 | 1,181.77 | 72 | 11 | 1 |

Each row covers 600,000 intervals. Each capture started separately. Compilation, pauses and the one-second pilot are excluded. The 1 ms events are a subset of the 200 µs events.

![Per-second maximum absolute jitter](timing.png)

## Interpret the measurements

For each pair of successive timestamp signal values, subtract 100 µs from the interval to get jitter. The controller's execution-time signal reports the preceding step, so the initial reading is discarded. P99 uses the nearest rank. Drift is timestamp span minus nominal model duration.

Run 2 ended only 49.89 µs behind nominal time, although the largest absolute cumulative deviation reached 1,339.66 µs. A short interval can offset a long one in the average. External deadline monitoring would be needed to establish deadline misses. No controlled load sweep or independent timing reference was used.

## Reproduce

1. Download the repository. Open this folder in MATLAB on a configured Windows Desktop Real-Time host. See [requirements](README.txt).
2. Run `START_HERE` with the kernel idle. It performs a synthetic check, a pilot and three independent 60-second runs. The 1% pilot tolerance screens mean rate only.
3. Inspect the new `results` folder for the batch summary and each run's per-second CSV. Timing will vary with the host and background activity.

To inspect the archived measurements without MATLAB, use [three run summaries](runs.csv) and [180 one-second windows](seconds.csv). With Python and Matplotlib installed, run `python timing/plot.py` from the repository root to verify aggregate counts and regenerate the chart.

The CSVs omit local directories. The additional GapsGe1ms column was counted from the original timestamp vectors using a 1,000 µs threshold. Raw workspace dumps and machine metadata are excluded. To recompute that count from a new capture, load its timing.mat and evaluate `sum(diff(t)*1e6 >= 1000)` in MATLAB.
