#!/usr/bin/env bash
# Provenka T03 history lab setup. Synthetic data only.
# Candidate instructions are in README.md next to this file.
#
# Maintainer notes:
# - The lab is built with Git plumbing (hash-object, mktree, commit-tree, update-ref),
#   so the candidate's files and existing branches are never modified. The only
#   checkout is the brief visit to t03/lost at the end, which puts it in the reflog.
# - Author, committer, dates and signing are fixed, so every run produces the same
#   SHAs. The self-check enforces this before any branch is created.
# - Changing any lab content (including the text inside check_sh and lab_md) changes
#   the SHAs: update the expected values in the self-check and the private reviewer
#   answer key together, and publish under a new tag.
set -euo pipefail

fail() { echo "t03-setup: $*" >&2; exit 1; }

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || fail "run this inside your Git workbench repository."
[ -z "$(git rev-parse --show-prefix)" ] || fail "run this from the repository root."
current=$(git symbolic-ref --quiet --short HEAD) || fail "check out a branch (for example main) first."
[ -z "$(git status --porcelain)" ] || fail "commit or stash your changes first; the working tree must be clean."
for b in t03/main t03/feature-prices t03/wip t03/lost; do
  if git rev-parse --verify --quiet "refs/heads/$b" >/dev/null; then
    fail "branch $b already exists. Delete the t03/* branches first if you want to start the lab again."
  fi
done

export GIT_AUTHOR_NAME="Provenka Lab" GIT_AUTHOR_EMAIL="lab@example.invalid"
export GIT_COMMITTER_NAME="Provenka Lab" GIT_COMMITTER_EMAIL="lab@example.invalid"
base_time=1767596400   # 5 January 2026 09:00 SAST

blob() { printf '%s' "$1" | git hash-object -w --stdin; }

check_sh='#!/bin/sh
# Exits 0 when menu.csv is valid and 1 when it is not.
# Usable with: git bisect run sh check.sh
set -eu
f=menu.csv
head -n 1 "$f" | grep -qx "item,price_cents" || { echo "bad header"; exit 1; }
tail -n +2 "$f" | awk -F, '"'"'NF != 2 || $2 !~ /^[1-9][0-9]*$/ { print "bad row " NR + 1 ": " $0; bad = 1 } END { exit bad }'"'"'
dups=$(tail -n +2 "$f" | cut -d, -f1 | sort | uniq -d)
[ -z "$dups" ] || { echo "duplicate item: $dups"; exit 1; }
echo ok
'
lab_md='# T03 history lab

Fictional cafe menu used by the Provenka T03 Task. Prices are in ZAR cents.
Run `sh check.sh` to validate menu.csv.
'
B_ATTR=$(blob '* text eol=lf
')
B_CHECK=$(blob "$check_sh")
B_LAB=$(blob "$lab_md")

# tree <menu.csv content> [extra "name<TAB>content" ...]
tree() {
  local menu=$1; shift
  {
    printf '100644 blob %s\t.gitattributes\n' "$B_ATTR"
    printf '100644 blob %s\tLAB.md\n' "$B_LAB"
    printf '100755 blob %s\tcheck.sh\n' "$B_CHECK"
    printf '100644 blob %s\tmenu.csv\n' "$(blob "$menu")"
    local extra
    for extra in "$@"; do
      printf '100644 blob %s\t%s\n' "$(blob "${extra#*	}")" "${extra%%	*}"
    done
  } | git mktree
}

n=0
# commit <tree> <message> [parent]
commit() {
  n=$((n + 1))
  local when="$((base_time + n * 3600)) +0200"
  if [ $# -ge 3 ]; then
    GIT_AUTHOR_DATE="$when" GIT_COMMITTER_DATE="$when" git commit-tree --no-gpg-sign "$1" -p "$3" -m "$2"
  else
    GIT_AUTHOR_DATE="$when" GIT_COMMITTER_DATE="$when" git commit-tree --no-gpg-sign "$1" -m "$2"
  fi
}

H='item,price_cents'
M1="$H
Filter coffee,2200
Flat white,3200
Rooibos tea,1800
Toast and jam,2500
Muesli bowl,4200
"
M2="${M1}Omelette,6500
Flapjacks,4800
"
M3="${M2}Iced tea,2800
Fresh orange juice,3500
"
M4=${M3/Flat white,3200/Cortado,3200}
M5=${M4/Muesli bowl,4200/Muesli bowl,42.00}
M6="${M5}Chicken wrap,7200
Veg curry,6800
"
M7="${M6}TEST ITEM,1
"
M8=${M7/Toast and jam,2500/Toast and jam,2500
Malva pudding,4500}

c1=$(commit "$(tree "$M1")" "Add menu and price check")
c2=$(commit "$(tree "$M2")" "Add breakfast items" "$c1")
c3=$(commit "$(tree "$M3")" "Add cold drinks" "$c2")
c4=$(commit "$(tree "$M4")" "Rename Flat white to Cortado" "$c3")
c5=$(commit "$(tree "$M5")" "Tidy menu formatting" "$c4")
c6=$(commit "$(tree "$M6")" "Add lunch items" "$c5")
c7=$(commit "$(tree "$M7")" "Add temporary test item (do not ship)" "$c6")
c8=$(commit "$(tree "$M8")" "Add dessert" "$c7")

F1=${M3/Filter coffee,2200
Flat white,3200/Filter coffee,2400
Flat white,3500}
F2="${F1}Cappuccino,3400
"
f1=$(commit "$(tree "$F1")" "Raise coffee prices for 2027" "$c3")
f2=$(commit "$(tree "$F2")" "Add cappuccino" "$f1")

S1='# Weekly specials
'
S2="$S1
## Weekdays
"
S3="${S2}- Monday: two coffees for R40
"
S4="${S3}- Wednesday: free muffn with any breakfast
"
S5=${S4/muffn/muffin}
S6="$S5
## Weekends
- Saturday: family breakfast deal
"
S7="${S6}- Sunday: half-price juice before 10:00
"
w=$c2
i=0
for msg in "wip" "wip" "more" "wip again" "fix" "weekend stuff" "done"; do
  i=$((i + 1))
  var="S$i"
  w=$(commit "$(tree "$M2" "specials.md	${!var}")" "$msg" "$w")
done

CATERING='item,price_cents
Sandwich platter,45000
Muffin tray,32000
'
lost=$(commit "$(tree "$M6" "catering.csv	$CATERING")" "Add catering price list" "$c6")

# Self-check: the lab must match the reviewers' answer key exactly. Nothing has
# been added to your branches yet, so a failure here leaves your repository as it was.
expect() {
  [ "$1" = "$2" ] || fail "self-check failed ($3). This script was modified or did not download correctly; download it again and rerun. If it still fails, contact Provenka support with this message and the output of: git --version; git rev-parse --show-object-format"
}
expect "$c8" c80985ab897e7b97338bce5b09950bee0b490e0f "t03/main"
expect "$f2" 55bf69ce8391e2a768ee99e9e56b614bd19ffa75 "t03/feature-prices"
expect "$w" 8a71731a0b08cc3f36283ccb6ffeec8a3e537be7 "t03/wip"
expect "$lost" 95831f18ca1eb0c87cafaf008150b0c5d62cf126 "t03/lost"

git update-ref refs/heads/t03/main "$c8" ''
git update-ref refs/heads/t03/feature-prices "$f2" ''
git update-ref refs/heads/t03/wip "$w" ''
git update-ref refs/heads/t03/lost "$lost" ''

# Visit t03/lost so it appears in the HEAD reflog, then delete it.
git checkout --quiet t03/lost
git checkout --quiet "$current"
git branch --quiet -D t03/lost

echo "T03 lab created: t03/main, t03/feature-prices and t03/wip."
echo "Next: git push -u origin t03/main t03/feature-prices t03/wip"
echo "Then follow the steps in the T03 brief. Note: one lab branch was deleted on purpose."
