#!/bin/bash
# Checks undo, redo and back on awkward projects. Usage: tests/save-points.sh [shell]
SH=${1:-sh}; GOAT=$(cd "$(dirname "$0")/.." && pwd)/skills/promptgoat/scripts/goat.sh; W=$(mktemp -d "${TMPDIR:-/tmp}/goat test.XXXX"); W=$(cd "$W" && pwd -P); pass=0; fail=0
ok(){ if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
G(){ $SH "$GOAT" "$P" "$@"; }
snap(){ (cd "$P" && find . -path ./.promptgoat -prune -o -name .git -prune -o -type f -print0 | sort -z | xargs -0 shasum; find . -path ./.promptgoat -prune -o -name .git -prune -o -type l -print | sort | while read -r l; do echo "$l $(readlink "$l")"; done); }

# --- plain folder, awkward names
P="$W/plain proj"; mkdir -p "$P"; cd "$P"
ok "status on empty exits 0" 'G status >/dev/null'
ok "status creates nothing" '[ ! -e "$P/.promptgoat" ]'
ok "undo with no steps fails" '! G undo >/dev/null'
printf 'a\r\nb\n' > "crlf.txt"; echo hi > "sp ace [x]*.txt"; echo é > "né.txt"; echo q > 'quo"te.txt'; echo d > -dash; ln -s crlf.txt link; printf '#!/bin/sh\n' > run.sh; chmod +x run.sh
s0=$(snap)
G start "First	thing" <<'X' >/dev/null
You said: make it `cool` $HOME "now"
Goal: x
X
ok "brief is literal" 'grep -q "make it \`cool\` \$HOME" .promptgoat/steps/1.md'
echo new > new.txt; mkdir -p deep/er; echo z > deep/er/z; rm 'quo"te.txt'; echo changed > "sp ace [x]*.txt"; chmod -x run.sh; s1=$(snap)
out=$(printf 'It works now.\n- a\n- b\nnote: the page = pricing.html\nnote: the page = pricing.html\n' | G finish); echo "$out"
ok "finish twice fails" '! echo x | G finish >/dev/null'
ok "note once" '[ $(grep -c pricing .promptgoat/notes.md) = 1 ]'
ok "note not in log" '! grep -q note: .promptgoat/log.md'
G start "Second" </dev/null >/dev/null; echo two > two.txt; echo "Second done" | G finish >/dev/null; s2=$(snap)
echo manual > manual.txt; s2m=$(snap)
G undo; ok "undo restores step1 state" '[ "$(snap)" = "$s1" ]'
G undo >/dev/null; ok "undo to start" '[ "$(snap)" = "$s0" ] && [ -x run.sh ] && [ ! -d deep ]'
ok "undo past start fails" '! G undo >/dev/null'
G status
G redo >/dev/null; ok "redo 1" '[ "$(snap)" = "$s1" ]'
G redo >/dev/null; ok "redo 2 keeps manual edits" '[ "$(snap)" = "$s2m" ]'
ok "redo empty fails" '! G redo >/dev/null'
G back 1 >/dev/null; ok "back 1" '[ "$(snap)" = "$s1" ]'
G start "Branch" </dev/null >/dev/null; echo b > b.txt; echo "Branched" | G finish >/dev/null
G log; ok "branch marks undone" 'G log | grep -q "2. Second: Second done (undone)"'
G undo >/dev/null; ok "undo branch returns to step 1" '[ "$(cat .promptgoat/current)" = 1 ] && [ "$(snap)" = "$s1" ]'
G back 0 >/dev/null; ok "back 0" '[ "$(snap)" = "$s0" ]'
G back 2 >/dev/null; ok "back 2 (undone step reachable)" '[ "$(snap)" = "$s2" ]'
ok "back 99 / junk fail" '! G back 99 >/dev/null; ! G back foo >/dev/null'
G start "Half" </dev/null >/dev/null; echo half > half.txt; G undo >/dev/null; ok "undo unfinished step" '[ ! -e half.txt ]'

# --- existing git repo with hooks, LFS attrs, staged work, subdir start
P="$W/repo"; mkdir -p "$P/sub"; cd "$P"; git init -q; git config user.email a@b; git config user.name a
printf '*.bin filter=lfs diff=lfs merge=lfs -text\n* text=auto eol=crlf\n' > .gitattributes; echo .env > .gitignore; echo S=1 > .env
printf 'raw\n' > a.bin; echo one > f; git add -A 2>/dev/null; git commit -qm i 2>/dev/null
echo staged > s; git add s; echo '#!/bin/sh
exit 1' > .git/hooks/pre-commit; chmod +x .git/hooks/pre-commit
before=$(git status --porcelain; git rev-parse HEAD; git stash list; git branch -a); s0=$(snap)
P="$W/repo/sub"; G start "x" </dev/null; P="$W/repo"
ok "root is repo top" '[ -d "$W/repo/.promptgoat" ] && [ ! -e "$W/repo/sub/.promptgoat" ]'
ok "user git untouched" '[ "$(git status --porcelain; git rev-parse HEAD; git stash list; git branch -a)" = "$before" ]'
echo 2 > f; echo r2 > a.bin; echo S=2 > .env; echo ok | G finish; G undo
ok "repo files back, .env kept" '[ "$(cat f)" = one ] && [ "$(cat a.bin)" = raw ] && [ "$(cat .env)" = S=2 ]'
ok "user git untouched after undo" '[ "$(git status --porcelain; git rev-parse HEAD; git stash list; git branch -a)" = "$before" ]'

# --- nested project made mid-step, with and without a commit
P="$W/outer"; mkdir -p "$P"; cd "$P"; echo o > o; G start "make app" </dev/null >/dev/null
mkdir -p app/src app/node_modules/x empty; (cd app && git init -q && echo secret > .env && echo .env > .gitignore && echo 1 > src/i.js && echo j > node_modules/x/j); (cd empty && git init -q)
echo made | G finish; G start "edit app" </dev/null >/dev/null; echo 2 > app/src/i.js; echo n > app/src/new.js; echo e | G finish
ok "nested env not stored" '! GIT_DIR=.promptgoat/git git ls-files | grep -q "env$\|node_modules"'
G undo >/dev/null; ok "nested edit undone" '[ "$(cat app/src/i.js)" = 1 ] && [ ! -e app/src/new.js ] && [ -d app/.git ]'
G undo; ok "nested app files removed, ignored kept" '[ ! -e app/src/i.js ] && [ -e app/.env ] && [ -d app/.git ]'
G redo >/dev/null; ok "nested redo" '[ "$(cat app/src/i.js)" = 1 ]'

# --- big file, and a file ignored later then recreated
P="$W/big"; mkdir -p "$P"; cd "$P"; dd if=/dev/zero of='big [1].bin' bs=1000000 count=21 2>/dev/null; echo c > conf
G start one </dev/null; rm conf; echo x | G finish >/dev/null; echo conf > .gitignore; echo precious > conf; echo l > later
G undo; ok "big file kept" '[ -s "big [1].bin" ]'; ok "conf restored" '[ "$(cat conf)" = c ]'
G redo >/dev/null; ok "ignored file in the way was saved" '[ "$(cat conf)" = precious ]'

# --- home folder
P="$W/home"; mkdir -p "$P"; ok "home refused" '! (HOME="$P" G start x </dev/null) >/dev/null && [ ! -e "$P/.promptgoat" ]'
# --- hostile caller env
P="$W/env"; mkdir -p "$P"; cd "$P"; echo 1 > a; ok "caller GIT_ env ignored" 'GIT_INDEX_FILE=/nope GIT_DIR=/nope G start x </dev/null >/dev/null'
echo "$SH: $pass passed, $fail failed"; rm -rf "$W"
