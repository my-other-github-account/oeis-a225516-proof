#!/bin/bash
set -euo pipefail
root="$PWD"; work=$(mktemp -d); cd "$work"; mkdir -p gate/{statements,proofs,tools,data}
git clone -q https://github.com/google-deepmind/formal-conjectures fc; git -C fc checkout -q 9097e2f90e66d2f6244209cb1c07f7120d17ec53; (cd fc; lake exe cache get)
cp "$root/proofs/oeis-a225516.lean" gate/proofs/
curl -fsSL https://raw.githubusercontent.com/max-otc/open-math-agents/a936c48c1d5b35efb4b2717e49ae16aacf72c364/statements/oeis-a225516.lean -o gate/statements/oeis-a225516.lean
cd gate
curl -fsSL https://raw.githubusercontent.com/lefttosolve2/open-math-agents/20be8264aeefe3738f97e137c7c5596d6735c75a/tools/check.sh -o tools/check.sh
curl -fsSL https://raw.githubusercontent.com/lefttosolve2/open-math-agents/20be8264aeefe3738f97e137c7c5596d6735c75a/tools/lint.py -o tools/lint.py
curl -fsSL https://raw.githubusercontent.com/lefttosolve2/open-math-agents/20be8264aeefe3738f97e137c7c5596d6735c75a/tools/oma_audit.lean -o tools/oma_audit.lean
curl -fsSL https://raw.githubusercontent.com/lefttosolve2/open-math-agents/20be8264aeefe3738f97e137c7c5596d6735c75a/data/catalog.json -o data/catalog.json
curl -fsSL https://raw.githubusercontent.com/lefttosolve2/open-math-agents/20be8264aeefe3738f97e137c7c5596d6735c75a/data/extra2.json -o data/extra2.json
curl -fsSL https://raw.githubusercontent.com/lefttosolve2/open-math-agents/20be8264aeefe3738f97e137c7c5596d6735c75a/data/extra3.json.gz -o data/extra3.json.gz
curl -fsSL https://raw.githubusercontent.com/lefttosolve2/open-math-agents/20be8264aeefe3738f97e137c7c5596d6735c75a/data/extra.json -o data/extra.json
curl -fsSL https://raw.githubusercontent.com/lefttosolve2/open-math-agents/20be8264aeefe3738f97e137c7c5596d6735c75a/data/placeholders.json -o data/placeholders.json
python3 - "$root/qualification.json" <<'PY'
import hashlib,json,pathlib,sys
q=json.load(open(sys.argv[1])); hashes=dict(q['hashes']); hashes.update({'statements/oeis-a225516.lean':q['statement'],'proofs/oeis-a225516.lean':q['gate']['proof_sha256']}); assert all(hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()==h for p,h in hashes.items())
PY
OMA_FC="$work/fc" bash tools/check.sh proofs/oeis-a225516.lean "$work/verdict.json"; cat "$work/verdict.json"
