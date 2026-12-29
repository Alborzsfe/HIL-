# Archived software-only result data

Recorded 29 December 2026, MATLAB R2024b / Simulink on Windows. The Buck model is an averaged state-space model (24 V, 1 mH, 470 µF, 12 Ω); 100 µs integration, 10 ms PI update. The files are not measurements of a physical converter.

- `buck_simulink_trace.csv`: the 201 **actual** plant samples at the recorded controller time instants, selected from the 20,001-sample source trace (not interpolated or synthesized).
- `buck_simulink_control.csv`: all 201 recorded control instants; duty and validity.
- `buck_c_replay.csv`: actual host C replay comparison. All 201 differences are 0 ppm.
- `buck_voltage_1ms.csv`: every tenth row of the original 100 µs plant log for plotting (1 ms spacing; not used in numerical solver comparison).
- `buck_voltage.svg`: visualization of that decimated trace against the commanded 200 ms startup ramp.
- `buck_simulink_metrics.csv`, `buck_mock_metrics.csv`, `buck_ramp_metrics.csv`: original summary metrics from the Simulink mock loop, independent step-reference solver comparison, and independent ramp-reference solver comparison. Step and ramp are distinct tests.
- `host_test_result.txt`: concise verified result from rerunning C tests against this archival replay fixture.

Run `python usb_bridge/run_host_tests.py` from the repository root to reproduce the C protocol and replay checks. MATLAB builders generate the full trace; no original local paths or workspace dumps are included.
