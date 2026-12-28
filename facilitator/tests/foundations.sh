#!/bin/bash
# Test the actual facilitator archives, without a CK-X session, Redis or host routes.
set -euo pipefail
cd "$(dirname "$0")/../assets/exams/foundations"
if (( $# == 0 )); then set -- linux-* network-*; fi
for id in "$@"; do
    [[ $id =~ ^(linux|network)-[0-9]{3}$ && -f "$id/config.json" ]]
    echo "Testing $id"
    docker compose exec -T facilitator tar -C "assets/exams/foundations/$id" -cf - assets.tar.gz answers.md |
    docker compose exec -T -u candidate jumphost unshare --mount --propagation private --net \
        --pid --fork --kill-child --mount-proc bash -ec "$(cat <<'TEST'
set -uo pipefail
mount -t tmpfs tmpfs /tmp
cd /tmp
tar xf -
mkdir exam-assets
tar -xzf assets.tar.gz -C exam-assets
s=/tmp/exam-assets/scripts
chmod -R +x "$s"
start=$SECONDS
"$s/setup/q1_setup.sh"
cd /tmp/exam
echo "Setup: $((SECONDS-start))s"
./lab true
python3 - <<'PY'
import re
from pathlib import Path
steps=re.findall(r"~~~bash\n(.*?)\n~~~", Path("/tmp/answers.md").read_text(),re.S)
assert len(steps)==4 and steps[0]=="cd /tmp/exam"
for i,step in enumerate(steps[1:],1):
    Path(f"/tmp/solve{i}").write_text(step+"\n")
PY
reject() {
    if "$1" >/dev/null 2>&1; then
        echo "Unexpected pass: $1" >&2
        exit 1
    fi
}
for f in "$s"/validation/*.sh; do reject "$f"; done
for i in 1 2 3; do
    check="$s/validation/q${i}_s1.sh"
    reject "$check"
    # Answers overwrite the entire report, so compare keys with the original template.
    if [[ -f q$i.txt ]]; then cut -d= -f1 "q$i.txt" | sort >"/tmp/keys$i"; fi
    bash -e "/tmp/solve$i" >/dev/null
    if [[ -f /tmp/keys$i ]]; then cut -d= -f1 "q$i.txt" | sort | diff -u "/tmp/keys$i" -; fi
    sleep .3
    "$check" >/dev/null
    if [[ -f q$i.txt ]]; then
        cp "q$i.txt" /tmp/correct
        sed -i '1s/=.*/=WRONG/' "q$i.txt"
        reject "$check"
        cp /tmp/correct "q$i.txt"
    fi
done
for f in "$s"/validation/*.sh; do "$f" >/dev/null; done
# Removing the session marker should stop PID 1 of the nested namespace.
rm .session
for i in {1..40}; do
    if ! kill -0 "$(cat .pid)" 2>/dev/null; then echo PASS; exit 0; fi
    sleep .1
done
echo "Sandbox still running" >&2
exit 1
TEST
)"
done
