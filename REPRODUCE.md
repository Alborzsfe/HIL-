# Reproduction guide

Twelve independent MATLAB and Simulink experiments, from a sine wave to finite-control-set direct power control. All use a **100 µs** nominal step.

[Plain text guide](README.txt) · [راهنمای فارسی](README_FA.txt)

## Requirements

Use a short, writable local folder and extract all files before running.
The reference environment is MATLAB R2024b with Simulink on 64-bit Windows.
Offline simulation uses no real-time kernel. Full runs need Simulink Desktop
Real-Time, its installed kernel and a working sldrt.tlc build setup with
Simulink Coder. Tests 12 and 13 also use the MATLAB Function block and
Stateflow API (sfroot). Other releases and operating systems are unverified.
The circuits and grid are simulated. No physical I/O or board is used.

## Run one experiment

Copy just Test_10_ThreePhase_100us/ including templates/. In MATLAB set
Current Folder to that copied directory. For the full test, run

```matlab
clc;
Test10_ThreePhase_Auto('all');
```

Use 'offline' for a first check. Every test provides its own README.txt
and unique entry point. No other test, shared helper or previous result
is required. Do not execute the templates directly. For Tests 05 through 13
the runner builds the experiment from a local RC and logging scaffold.
The configured model is saved under results/ in the selected experiment.

## Run several experiments

Set MATLAB Current Folder to the extracted project root, next to run_all.m.
For a first check of every experiment without the real-time kernel, run

```matlab
clc;
reports = run_all('offline');
```

For the complete suite with kernel timing, run

```matlab
clc;
reports = run_all('all');
```

To run only Tests 05 and 10 from this root, run

```matlab
clc;
reports = run_all('all',[5 10]);
```

The optional root launcher runs sequentially and stops at the first error.
It restores the original folder. Each returned cell holds a CopyMe.txt path.
A complete run makes 42 captures. Test 13 runs three cases per mode.
Each simulation spans 100 ms of model time. Compiling can take much longer.

## Experiments

| ID | Instructions | MATLAB entry point |
| --- | --- | --- |
| 01 | [Sine wave](Test_01_Sine_100us/README.txt) | [Test01_Sine_Auto.m](Test_01_Sine_100us/Test01_Sine_Auto.m) |
| 03 | [RC charging](Test_03_RC_100us/README.txt) | [Test03_RC_Auto.m](Test_03_RC_100us/Test03_RC_Auto.m) |
| 04 | [RL current](Test_04_RL_100us/README.txt) | [Test04_RL_Auto.m](Test_04_RL_100us/Test04_RL_Auto.m) |
| 05 | [Series RLC response](Test_05_RLC_100us/README.txt) | [Test05_RLC_Auto.m](Test_05_RLC_100us/Test05_RLC_Auto.m) |
| 06 | [Buck converter](Test_06_Buck_100us/README.txt) | [Test06_Buck_Auto.m](Test_06_Buck_100us/Test06_Buck_Auto.m) |
| 07 | [Boost converter](Test_07_Boost_100us/README.txt) | [Test07_Boost_Auto.m](Test_07_Boost_100us/Test07_Boost_Auto.m) |
| 08 | [Inverting buck-boost](Test_08_BuckBoost_100us/README.txt) | [Test08_BuckBoost_Auto.m](Test_08_BuckBoost_100us/Test08_BuckBoost_Auto.m) |
| 09 | [Single-phase inverter](Test_09_Inverter_100us/README.txt) | [Test09_Inverter_Auto.m](Test_09_Inverter_100us/Test09_Inverter_Auto.m) |
| 10 | [Three-phase inverter](Test_10_ThreePhase_100us/README.txt) | [Test10_ThreePhase_Auto.m](Test_10_ThreePhase_100us/Test10_ThreePhase_Auto.m) |
| 11 | [Three-phase power](Test_11_PQ_100us/README.txt) | [Test11_PQ_Auto.m](Test_11_PQ_100us/Test11_PQ_Auto.m) |
| 12 | [Predictive direct power control](Test_12_DPC_100us/README.txt) | [Test12_DPC_Auto.m](Test_12_DPC_100us/Test12_DPC_Auto.m) |
| 13 | [Delay compensation in FCS-DPC](Test_13_DPC_Delay_100us/README.txt) | [Test13_DPC_Delay_Auto.m](Test_13_DPC_Delay_100us/Test13_DPC_Delay_Auto.m) |

## Local runner modes

- **offline**  Run a normal Simulink simulation.
- **rt**  Run in the Desktop Real-Time kernel and log execution time.
- **jitter**  Run in the kernel with execution time and Timestamp signals.
- **all**  Start a new batch with offline, rt and jitter in sequence.
- **resume**  Continue the newest plan, skipping validated captures.
- **report**  Recreate the summary for the newest finished batch without running models.

A single mode creates a separate batch. To compare three modes, use 'all'.
If a single-mode batch finished last, 'report' describes that batch.
Use 'resume' before starting any other batch. Start fresh after editing the code.

## Results and recovery

Each invocation that collects data writes results/Batch_<time>/ locally.
Plan.mat records the modes. Validated.mat marks a completed capture.
The mode folders contain the configured SLX, Raw.mat, Analysis.mat,
Samples.csv and Summary.txt. Finished.mat marks a finished batch.
Report_<time>/ contains CopyMe.txt, detailed output and PNG plots.
A sibling ZIP packages the report. Keep the experiment folder for reruns.
Check the batch error log if the run stops. A kernel failure may require
closing an active external simulation before resuming. No kernel reset is
performed by these scripts. Never run two kernel jobs at once.

## Interpreting timing

Each capture covers 0 to 100 ms inclusive at a 100 us nominal step.
1001 samples give 1000 intervals. Numerical checks use model time.
Execution time is reported for the preceding step. Jitter uses differences
of the timestamp signal minus 100 us. Separate runs do not establish a
hard real-time deadline guarantee. Timing varies by machine and load.

## Sharing

If MATLAB cannot find the function, check Current Folder and use which -all
with its name. Do not use addpath(genpath(...)) on old results. Prefer a
short path such as C:/DPC on Windows to leave room for build files.
Keep the three templates, .m file and README.txt together for each test.
Do not publish generated results without reviewing local paths and metadata.
The .gitignore excludes results, builds and caches. The .gitattributes file
keeps SLX models binary. For a web upload, start from a clean extracted copy.
Historical reports are provided in docs/reports/. Test 02 has an archived report only; its runnable model is not included.
