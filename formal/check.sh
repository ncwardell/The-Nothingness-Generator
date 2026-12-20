#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
lean --version
# Catch orphan modules, including proof files outside the Lake library.
python3 - <<'PY'
from pathlib import Path
root = Path("..")
registered = set(Path("Proofs.lean").read_text().splitlines())
for p in root.rglob("*.lean"):
    if {".lake", ".git"} & set(p.parts):
        continue
    rel = p.relative_to(root)
    if str(rel) in ("formal/Audit.lean", "formal/Proofs.lean"):
        continue
    module = ".".join(rel.with_suffix("").parts[1:])
    if rel.parts[:2] != ("formal", "Proofs") or "import " + module not in registered:
        raise SystemExit(f"Unregistered Lean file {rel}. Use formal/Proofs and import it in Proofs.lean")
PY
lake build
lake env lean -DwarningAsError=true Audit.lean
