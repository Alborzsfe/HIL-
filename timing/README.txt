Test 12 FCS-DPC timing study | Alborz HIL Lab
Derived from https://github.com/Alborzsfe/HIL- Test 12. Baseline captures completed on the test host.
Extract to a short writable Windows folder. Use MATLAB R2024b with Simulink,
Simulink Coder, Stateflow API, installed Desktop Real-Time kernel and a
working sldrt.tlc build setup. No physical I/O. Run one kernel job at a time.
Set Current Folder here and run START_HERE. Keep templates/ in place.
This runs a synthetic check, 1 s pilot and three independent 60 s runs.
The pilot mean-period threshold of 1% is a screening choice, not certification.
External-mode buffer sizes and host memory may limit logging duration.
If a long capture fails, check Error.txt, rtwho and partial logs.
Try run_stability(10,1,'diagnostic') for a shorter diagnostic.
Optional: run_stability(60,3,'loaded') while maintaining a documented
representative workload. The label does not create load. Record power mode,
CPU, OS, hypervisor settings and concurrent tasks for every comparison.
Optional: run_stability(600,1,'extended') only after validating buffer capacity.
Never concatenate shorter runs into a continuous trace. Startup is included.
The 100 us step, original initial reference changes and eight-state controller
are retained. Most of the extended run is at constant references.
Results: each batch has plan.mat and summary.csv. Each capture has Raw.mat,
timing.mat, metrics.csv and windows.csv (one row per second). A finished.mat
marker means capture and analysis completed, not a timing pass.
OverBudget counts measured previous-step computation >100 us. GapsGe2T counts
timestamp gaps >=200 us. AbsGt5 counts absolute interval error >5 us.
Drift is actual timestamp span minus nominal span. Quantiles are nearest rank.
These are log-based indicators, not verified deadline misses or external I/O latency.
Compare run-level maxima, tail percentiles and per-second trends across repeats.
Review metadata and local paths before sharing raw files.
