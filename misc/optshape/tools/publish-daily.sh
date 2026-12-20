#!/bin/bash
# Publish one successful optshape prove.
#
# Order is fixed. The wiki push is first: a refused wiki token must not
# record stamps, or the next run would skip and leave the wiki stale.
# The repository report commit is second, and only when PUBLISH_MASTER
# is true (the workflow ref is refs/heads/master). The data-branch
# stamps are last. Any failure before that push leaves the stamps
# unrecorded, so the next run proves again and each stage retries.
# A stage with no diff does not commit, matching the old data-branch
# `git diff --cached --quiet` check.
#
# A workflow_dispatch from a branch other than master still publishes
# the wiki. Data stamps are recorded only on a master-ref run, after
# the wiki and repository pushes succeed. A non-master dispatch does
# not record them. Its ext-commit can equal master's, and writing the
# new compiler stamps would make the next master run skip the
# repository refresh.
#
# Root README.md and misc/optshape/README.md are hand-written. prove and
# make_wiki do not regenerate lines in them. This script does not stage
# them.
#
# Run from the repository root, after prove, with versions.json and the
# optshape-data worktree in place. actions/checkout persists credentials
# by default (persist-credentials: true), and the master push uses that
# token: `git push origin HEAD:master` from whatever checkout shape the
# runner has, including a detached HEAD.
#
# OPTSHAPE_WIKI_URL overrides the wiki remote. The default is the
# z88dk-ext wiki via the built-in token. OPTSHAPE_DAY overrides the UTC
# date in the commit subjects.

set -euo pipefail

if [ -z "${GH_TOKEN:-}" ]; then
  echo "::error::GH_TOKEN is empty. Wiki publish needs the built-in GITHUB_TOKEN."
  exit 1
fi
case "${PUBLISH_MASTER:-}" in
  true|false) ;;
  *)
    echo "::error::PUBLISH_MASTER must be true or false."
    exit 1
    ;;
esac

if [ ! -f versions.json ]; then
  echo "::error::versions.json is missing. Nothing was published."
  exit 1
fi
if [ ! -e optshape-data/.git ]; then
  echo "::error::optshape-data worktree is missing. Nothing was published."
  exit 1
fi
for report_file in misc/optshape/REPORT.md misc/optshape/optshape.svg misc/optshape/optshape-z80.svg; do
  if [ ! -f "$report_file" ]; then
    echo "::error::Missing ${report_file}. Nothing was published."
    exit 1
  fi
done

day="${OPTSHAPE_DAY:-$(date -u +%F)}"
label=$(python3 misc/optshape/tools/stamps.py --short versions.json)
work="${RUNNER_TEMP:-$(mktemp -d)}"
page="${work}/Optshape.md"
python3 misc/optshape/scripts/make_wiki.py \
  --report misc/optshape/REPORT.md \
  --stamps versions.json \
  --date "$day" \
  --output "$page"
fails=$(python3 misc/optshape/scripts/make_wiki.py --count-checksum-fails --report misc/optshape/REPORT.md)
case $fails in
  ''|*[!0-9]*)
    echo "::error::checksum-fail count is not a number: $fails"
    exit 1
    ;;
esac
data_msg="optshape ${day} ${label}"
wiki_msg="Refresh optshape results (${day}; ${label})"
repo_msg="optshape: refresh report and diagrams (${day}; ${label})"
if [ "$fails" -gt 0 ]; then
  data_msg="${data_msg} checksum-fail ${fails}"
  wiki_msg="Refresh optshape results (${day}; ${label}; checksum-fail ${fails})"
fi

git_as_bot() {
  git -c user.name='github-actions[bot]' \
      -c user.email='41898282+github-actions[bot]@users.noreply.github.com' \
      "$@"
}

# Wiki first.
wiki_url="${OPTSHAPE_WIKI_URL:-https://x-access-token:${GH_TOKEN}@github.com/z88dk/z88dk-ext.wiki.git}"
# A fresh directory each run. Reusing one path makes a second publish in
# the same runner fail at clone, which hides the no-change path.
wiki_dir=$(mktemp -d "${work}/wiki.XXXXXX")
if ! git clone -q "$wiki_url" "$wiki_dir"; then
  echo "::error::Wiki clone with the built-in GITHUB_TOKEN failed. Publishing was not skipped and neither master nor the data branch was pushed. Fallback if org policy refuses this token: a fine-grained PAT scoped to z88dk-ext with Contents read/write, or data-branch-only publish. That fallback is a maintainer decision; this workflow does not switch to it."
  exit 1
fi
cp "$page" "$wiki_dir/Optshape.md"
cp misc/optshape/optshape.svg "$wiki_dir/optshape-web.svg"
cp misc/optshape/optshape-z80.svg "$wiki_dir/optshape-z80.svg"
git -C "$wiki_dir" add Optshape.md optshape-web.svg optshape-z80.svg
if git -C "$wiki_dir" diff --cached --quiet; then
  echo "::notice::Wiki already matches this prove. No wiki commit."
else
  git_as_bot -C "$wiki_dir" commit -q -m "$wiki_msg"
  if ! git -C "$wiki_dir" push -q; then
    echo "::error::Wiki push with the built-in GITHUB_TOKEN failed. Publishing was not skipped and neither master nor the data branch was pushed. Fallback if org policy refuses this token: a fine-grained PAT scoped to z88dk-ext with Contents read/write, or data-branch-only publish. That fallback is a maintainer decision; this workflow does not switch to it."
    exit 1
  fi
fi

# Repository report second. Push HEAD:master explicitly so a detached
# checkout and a local branch of another name both update master, and
# so a branch checkout cannot update its own upstream by accident.
if [ "$PUBLISH_MASTER" = "true" ]; then
  git add -- misc/optshape/REPORT.md misc/optshape/optshape.svg misc/optshape/optshape-z80.svg
  if git diff --cached --quiet; then
    echo "::notice::Repository report and diagrams already match this prove. No master commit."
  else
    git_as_bot commit -q -m "$repo_msg"
    if ! git push -q origin HEAD:master; then
      echo "::error::Push of the refreshed optshape report to master failed. The data branch was not pushed. The stamps were not recorded, so the next run will prove again."
      exit 1
    fi
  fi
else
  echo "::notice::Workflow ref is ${GITHUB_REF:-not master}. Not committing the report to master."
fi

# Data stamps last. Recorded only on a master-ref run, after the wiki
# and repository pushes above have succeeded. Skip the copy as well as
# the commit: a dirty data worktree would hide the unrecorded stamps
# from a later check in the same checkout.
if [ "$PUBLISH_MASTER" != "true" ]; then
  echo "::notice::Data stamps are not recorded on a non-master dispatch."
else
  mkdir -p optshape-data/optshape
  cp misc/optshape/REPORT.md optshape-data/optshape/REPORT.md
  cp misc/optshape/optshape.svg optshape-data/optshape/optshape.svg
  cp misc/optshape/optshape-z80.svg optshape-data/optshape/optshape-z80.svg
  cp versions.json optshape-data/optshape/versions.json
  git -C optshape-data add \
    optshape/versions.json \
    optshape/REPORT.md \
    optshape/optshape.svg \
    optshape/optshape-z80.svg
  if git -C optshape-data diff --cached --quiet; then
    echo "::notice::Data branch already matches this prove. No data commit."
  else
    git_as_bot -C optshape-data commit -q -m "$data_msg"
    if ! git -C optshape-data push -q origin HEAD:data; then
      echo "::error::Push of the optshape data branch failed. The stamps were not recorded, so the next run will prove again."
      exit 1
    fi
  fi
fi
