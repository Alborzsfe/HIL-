"""Static package check; does not execute MATLAB or validate timing."""
from pathlib import Path
import re
import zipfile

root = Path(__file__).resolve().parents[1]
launcher = (root / "run_all.m").read_text(encoding="utf-8")
tests = re.findall(r"^\s*(\d+), '([^']+)', '([^']+)';", launcher, re.M)
assert [int(n) for n, _, _ in tests] == [1, *range(3, 14)]
model_count = 0
for n, folder, function in tests:
    test = root / folder
    source = (test / (function + ".m")).read_text(encoding="utf-8-sig")
    assert re.search(r"^\s*function\b[^\n]*\b" + function + r"\b", source, re.M), folder
    assert (test / "README.txt").is_file(), folder
    templates = list((test / "templates").glob("*.slx"))
    assert len(templates) == 3, folder
    for template in templates:
        with zipfile.ZipFile(template) as archive:
            assert archive.testzip() is None, template
        model_count += 1
assert len(list((root / "docs" / "reports").glob("*.pdf"))) == 13
print(f"PASS: {len(tests)} test entry points, {model_count} SLX archives, 13 historical reports.")
print("Static check only. MATLAB/Simulink execution is not tested.")
