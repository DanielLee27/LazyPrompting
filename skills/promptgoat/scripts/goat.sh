#!/bin/sh
# promptgoat save points and step log.
#
#   goat.sh <project-dir> status | start "Title" | finish | undo | redo | back N | show N | log
#
# Everything lives in <project>/.promptgoat. Save points go in a private git
# store there, so the project's own git history, branches and staging area are
# never touched, and the project doesn't need to use git at all.
set -u

die() { echo "goat: $*"; exit 1; }

# Ignore the caller's git setup: hooks, signing, line-ending rules and so on
# could change or block a save.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_OBJECT_DIRECTORY GIT_COMMON_DIR GIT_NAMESPACE GIT_PREFIX
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=promptgoat GIT_AUTHOR_EMAIL=goat@localhost
export GIT_COMMITTER_NAME=promptgoat GIT_COMMITTER_EMAIL=goat@localhost

dir=${1:-}; cmd=${2:-status}
[ $# -ge 2 ] && shift 2 || shift $#
[ -n "$dir" ] || dir=$PWD
cd "$dir" 2>/dev/null || { echo "goat: can't open $dir"; [ "$cmd" = status ] && exit 0; exit 1; }

home=$(cd "${HOME:-/}" 2>/dev/null && pwd -P)
top=$(git rev-parse --show-toplevel 2>/dev/null)
[ -n "$top" ] && [ "$(cd "$top" && pwd -P)" != "$home" ] && cd "$top"
root=$(pwd -P)
G=$root/.promptgoat

g() { GIT_DIR="$G/git" GIT_WORK_TREE="$root" git -c core.quotePath=false "$@"; }
has() { g rev-parse -q --verify "refs/goat/$1" >/dev/null 2>&1; }
cur() { cat "$G/current" 2>/dev/null || echo 0; }
total() { if [ -f "$G/ledger" ]; then grep -c . "$G/ledger"; else echo 0; fi; }
parent() { awk -F'\t' -v n="$1" '$1==n{print $2}' "$G/ledger"; }
title() { awk -F'\t' -v n="$1" '$1==n{print $3}' "$G/ledger"; }

# Walk the project, skipping folders that are never saved.
walk() {
  find . \( -name node_modules -o -name .venv -o -name venv -o -name .next -o -name .promptgoat \) -prune -o "$@"
}

setup() {
  case $root in /|"$home") die "NOT SAVED: this is your home folder, not a project. Open a project folder first." ;; esac
  command -v git >/dev/null 2>&1 || die "NOT SAVED: git isn't installed, and save points need it."
  mkdir -p "$G/steps" || die "NOT SAVED: can't write to $root"
  echo '*' > "$G/.gitignore"
  [ -f "$G/git/HEAD" ] && return
  g init -q >/dev/null 2>&1 || die "NOT SAVED: couldn't create the save store"
  g config --unset core.worktree
  g config core.hooksPath /dev/null
  g config core.autocrlf false
  # Store files byte for byte, whatever the project's .gitattributes says (LFS too).
  mkdir -p "$G/git/info"
  echo '* -text -filter -ident !working-tree-encoding' > "$G/git/info/attributes"
}

# save <name>: record every project file as refs/goat/<name>
save() {
  ex=$G/git/info/exclude
  printf '%s\n' /.promptgoat/ node_modules/ .venv/ venv/ __pycache__/ .next/ .DS_Store > "$ex"

  : > "$G/skipped"
  walk -name .git -prune -o -type f -size +20000000c -print 2>/dev/null | while IFS= read -r f; do
    f=${f#./}
    g check-ignore -q -- "$f" && continue
    [ -n "$(g ls-files -- ":(literal)$f")" ] && continue
    printf '%s\n' "$f" >> "$G/skipped"
  done
  sed 's/[][*?\\]/\\&/g; s|^|/|' "$G/skipped" >> "$ex"

  # git skips over projects nested inside this one. Once a single file from
  # the nested project is in the index, git covers the rest of it normally.
  walk -name .git -prune -print 2>/dev/null | while IFS= read -r p; do
    d=${p#./}; [ "$d" = .git ] && continue
    d=${d%/.git}
    g check-ignore -q -- "$d" && continue
    [ -n "$(g ls-files -- ":(literal)$d" | head -n 1)" ] && continue
    f=$(find "$d" \( -name .git -o -name node_modules \) -prune -o -type f -print | while IFS= read -r c; do
      g check-ignore -q -- "$c" || { printf '%s\n' "$c"; break; }
    done)
    if [ -n "$f" ]; then g update-index --add -- "$f"
    else printf '/%s/\n' "$d" | sed 's/[][*?\\]/\\&/g' >> "$ex"; fi
  done

  err=$(g add -A 2>&1 >/dev/null) || die "NOT SAVED: $(printf '%s' "$err" | grep -v '^hint' | head -n 2)"
  record "$1"
}

record() {
  tree=$(g write-tree) && commit=$(g commit-tree "$tree" -m "$1") && g update-ref "refs/goat/$1" "$commit" ||
    die "NOT SAVED: git couldn't write the save point"
}

# Set the files aside so redo can bring them back.
stash_now() {
  k=$(g for-each-ref refs/goat/undo | grep -c .); k=$((k + 1))
  save "undo/$k"
}

# restore <from> <to>: make the files match <to>. <from> must be a fresh save.
restore() {
  # Files in the way that <from> doesn't hold (ignored ones) get saved too, so nothing is lost.
  g diff -z --name-only --no-renames --diff-filter=A "refs/goat/$1" "refs/goat/$2" | tr '\0' '\n' | while IFS= read -r f; do
    if [ -e "$f" ] || [ -L "$f" ]; then g add -f -- ":(literal)$f"; fi
  done
  record "$1"
  err=$(g read-tree -m -u "refs/goat/$1" "refs/goat/$2" 2>&1) || die "couldn't go back, files left as they were: $err"
  changed "refs/goat/$1" "refs/goat/$2"
  if g diff --name-only "refs/goat/$1" "refs/goat/$2" |
    grep -Eq '(^|/)(package(-lock)?\.json|pnpm-lock\.yaml|yarn\.lock|bun\.lockb?|requirements.*\.txt|pyproject\.toml|Gemfile\.lock|Podfile\.lock)$'; then
    echo "dependencies changed: reinstall them"
  fi
  echo "not covered: ignored files (.env, node_modules), databases, anything already pushed or deployed"
}

changed() {
  g diff --name-status --no-renames "$1" "$2" | awk -F'\t' '
    { n++; if (n <= 12) print "  " ($1=="A" ? "new" : $1=="D" ? "removed" : "changed") ": " $2 }
    END { if (!n) print "  no files changed"; if (n > 12) print "  and " n-12 " more" }'
}

warn_skipped() {
  [ -s "$G/skipped" ] && echo "too big to save (over 20 MB): $(head -n 3 "$G/skipped" | paste -sd, -)"
  return 0
}

# list <count>: recent steps with their one-line results, marking the current one
list() {
  c=$(cur); live=" "; n=$c
  while [ "${n:-0}" -gt 0 ]; do live="$live$n "; n=$(parent "$n"); done
  tail -n "$1" "$G/ledger" | while IFS="$(printf '\t')" read -r n _ t; do
    r=$(sed -n '/^## Result$/{n;p;q;}' "$G/steps/$n.md" 2>/dev/null)
    m=; case $live in *" $n "*) ;; *) m=" (undone)" ;; esac
    [ -z "$r" ] && r="not finished"
    [ "$n" = "$c" ] && m=" <- you are here"
    echo "$n. $t: $r$m"
  done
  [ "$c" = 0 ] && echo "you are here: before step 1"
  return 0
}

need_steps() { [ "$(total)" -gt 0 ] || die "no steps saved here yet"; }

case $cmd in
status)
  if [ "$(total)" -gt 0 ]; then
    [ -s "$G/notes.md" ] && { echo "Notes:"; tail -n 20 "$G/notes.md"; }
    echo "Recent steps:"; list 5
  else
    echo "First run in this project, nothing saved yet."
  fi
  command -v git >/dev/null 2>&1 || echo "git isn't installed, so save points won't work."
  exit 0 ;;

start)
  t=$(printf '%s' "${1:-}" | tr '\t\n' '  '); [ -n "$t" ] || die 'give the step a title: start "Title"'
  brief=$(cat)
  setup
  c=$(cur); n=$(($(total) + 1))
  save "$n/before"
  # An earlier step that was never finished ends where this one begins.
  [ "$c" -gt 0 ] && ! has "$c/after" && g update-ref "refs/goat/$c/after" "refs/goat/$n/before"
  printf '%s\t%s\t%s\n' "$n" "$c" "$t" >> "$G/ledger"
  printf '# %s. %s\n%s\n\n%s\n' "$n" "$t" "$(date '+%Y-%m-%d %H:%M')" "$brief" > "$G/steps/$n.md"
  echo "$n" > "$G/current"; : > "$G/redo"
  echo "saved. this is step $n"
  warn_skipped ;;

finish)
  need_steps; n=$(cur)
  { [ "$n" -gt 0 ] && ! has "$n/after"; } || die "no step in progress, run start first"
  text=$(cat)
  save "$n/after"
  printf '%s\n' "$text" | sed -n 's/^note: */- /p' | while IFS= read -r l; do
    grep -Fxq -- "$l" "$G/notes.md" 2>/dev/null || printf '%s\n' "$l" >> "$G/notes.md"
  done
  text=$(printf '%s\n' "$text" | sed '/^note:/d')
  printf '\n## Result\n%s\n' "$text" >> "$G/steps/$n.md"
  printf '## %s. %s\n%s\n\n%s\n\n' "$n" "$(title "$n")" "$(date '+%Y-%m-%d %H:%M')" "$text" >> "$G/log.md"
  echo "step $n logged. files:"
  changed "refs/goat/$n/before" "refs/goat/$n/after"
  warn_skipped ;;

undo)
  need_steps; n=$(cur); [ "$n" -gt 0 ] || die "already at the start, nothing to undo"
  stash_now
  echo "back to before step $n ($(title "$n")):"
  restore "undo/$k" "$n/before" || exit 1
  echo "$k $n" >> "$G/redo"; parent "$n" > "$G/current"
  printf '> Went back to before step %s\n\n' "$n" >> "$G/log.md" ;;

back)
  need_steps; n=${1:-}
  case $n in ''|*[!0-9]*) die "back needs a step number, like: back 2" ;; esac
  [ "$n" -le "$(total)" ] || die "there are only $(total) steps"
  if [ "$n" = 0 ]; then to=1/before; else to=$n/after; fi
  has "$to" || die "step $n was never finished, so there's no save from after it"
  c=$(cur); stash_now
  echo "back to right after step $n:"
  restore "undo/$k" "$to" || exit 1
  echo "$k $c" >> "$G/redo"; echo "$n" > "$G/current"
  printf '> Went back to right after step %s\n\n' "$n" >> "$G/log.md" ;;

redo)
  need_steps; [ -s "$G/redo" ] || die "nothing to redo"
  last=$(tail -n 1 "$G/redo")
  stash_now
  echo "brought back:"
  restore "undo/$k" "undo/${last% *}" || exit 1
  sed '$d' "$G/redo" > "$G/redo.new" && mv "$G/redo.new" "$G/redo"
  echo "${last#* }" > "$G/current"
  printf '> Redid, now at step %s\n\n' "${last#* }" >> "$G/log.md" ;;

show)
  need_steps; n=${1:-$(cur)}
  has "$n/before" || die "there is no step $n"
  to=refs/goat/$n/after; has "$n/after" || to=
  g diff --no-ext-diff "refs/goat/$n/before" $to | head -n 400 ;;

log)
  need_steps; list 30; echo "full log: $G/log.md" ;;

*) die "unknown command: $cmd" ;;
esac
