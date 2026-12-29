"""Run the portable C protocol and replay checks without MATLAB or hardware.
Use gcc/clang (Linux/macOS) or run from a Visual Studio Developer Command Prompt (Windows).
"""
from pathlib import Path
import os
import shutil
import subprocess
import tempfile

root = Path(__file__).resolve().parent
data = root / "data"

def run(args, cwd):
    subprocess.run(args, cwd=cwd, check=True)

def main():
    cc = shutil.which("cc") or shutil.which("gcc") or shutil.which("clang")
    cl = shutil.which("cl")
    if not (cc or cl):
        raise SystemExit("Install gcc/clang, or open a Visual Studio Developer Command Prompt.")
    ext = ".exe" if os.name == "nt" else ""
    with tempfile.TemporaryDirectory(prefix="hil-host-tests-") as directory:
        work = Path(directory)
        for name in ("hil_protocol.c", "hil_protocol.h", "test_protocol.c", "replay_simulink.c"):
            shutil.copyfile(root / name, work / name)
        for name in ("buck_simulink_trace.csv", "buck_simulink_control.csv"):
            shutil.copyfile(data / name, work / name)
        for name in ("test_protocol", "replay_simulink"):
            output = name + ext
            if cc:
                run([cc, "-std=c11", "-O2", "-Wall", "-Wextra", "hil_protocol.c", name + ".c", "-lm", "-o", output], work)
            else:
                run([cl, "/nologo", "/std:c11", "/W4", "/O2", "hil_protocol.c", name + ".c", "/Fe:" + output], work)
            run([str(work / output)], work)
    print("Both host-side tests passed. No device or USB timing was exercised.")

if __name__ == "__main__":
    main()
