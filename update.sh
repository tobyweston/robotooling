#!/usr/bin/env bash
#
# Commits changes to maven/ and debian/, refreshes the folder listings and pushes to the live site.
# temperature-machine's release_debian_package.sh runs this too, so keep it free of prompts and arguments.

set -euo pipefail
cd "$(dirname "$0")"

BRANCH=$(git rev-parse --abbrev-ref HEAD)
if [ "$BRANCH" != "gh-pages" ]; then
    echo 1>&2 "On branch '$BRANCH', but the live site is 'gh-pages'. Nothing published."
    exit 1
fi

# commit maven/ and debian/ if either has changed (an empty commit would be an error)
commit() {
    git add maven debian
    git diff --cached --quiet -- maven debian || git commit --quiet -m "$1" -- maven debian
}

# older installs read these copies (see the README)
cp debian/dists/stable/temperature-machine/binary-armhf/Packages{,.gz} debian/

commit "update repositories"

# the listings show commit dates, so this has to come after the commit above
./update-directory-indeces.sh
commit "update folder indices"

git push origin gh-pages
