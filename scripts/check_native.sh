#!/usr/bin/env bash
set -euo pipefail

ev=$1
reports=$2
mkdir -p "$reports"

"$ev" install --group native --group test --locked-wheels .github/locks/native-python-3.14.lock
cp evok.lock "$reports/evok.lock"
"$ev" sync
cmp evok.lock "$reports/evok.lock"
"$ev" env verify
"$ev" exec peaches verify --json > "$reports/verification.json"
"$ev" exec python -m pytest -q
"$ev" exec python -m pytest -o addopts= --collect-only -q > "$reports/pytest-tests.txt"

python - "$reports" <<'PY'
import json
import sys
from pathlib import Path

reports = Path(sys.argv[1])
verification = json.loads((reports / "verification.json").read_bytes())
stages = {stage["name"]: stage["evidence"] for stage in verification["stages"]}
native = stages["tests"]
coverage = stages["coverage"]
reference = []
for line in (reports / "pytest-tests.txt").read_text().splitlines():
    if "::" in line:
        filename, function = line.split("::", 1)
        parts = Path(filename).relative_to("tests").with_suffix("").parts
        reference.append(".".join((*parts, function)))

assert native["passed"] and reference
assert sorted(native["test_ids"]) == sorted(reference)
assert native["counts"]["passed"] == len(reference)
assert coverage["status"]["state"] == "complete"
assert coverage["measurement"]["statements"] >= coverage["measurement"]["covered"] > 0
(reports / "reference.json").write_text(json.dumps({"passed": sorted(reference)}))
PY

"$ev" build --cache --dist "$reports/dist" --receipt "$reports/build.json"
for format in whl tar.gz; do
  uv venv --python 3.14 "$reports/installed-$format"
  interpreter="$reports/installed-$format/bin/python"
  uv pip install --python "$interpreter" "$reports/dist/"*."$format"
  uv pip check --python "$interpreter"
  "$interpreter" -I - <<'PY'
from importlib.metadata import distribution
from kindof import inspect

assert inspect(int).type == "builtins.int"
metadata = distribution("kindof")
assert metadata.metadata["Requires-Python"] == ">=3.11"
assert not metadata.requires
assert metadata.locate_file("kindof/py.typed").is_file()
PY
done
