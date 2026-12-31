#!/usr/bin/env bash
#
# Writes an index.html listing into every folder under maven/ and debian/, as GitHub Pages doesn't list folders.
# Dates are when each file was last committed, so the output is the same on any machine. Hidden files and folders
# are left out, as GitHub Pages doesn't serve them.

set -euo pipefail
cd "$(dirname "$0")"

DATES=$(mktemp)
trap 'rm -f "$DATES"' EXIT

# "<path><tab><date>" for each file, newest commit first
git log --format='@%cs' --name-only -- maven debian |
    awk '/^@/ { date = substr($0, 2); next } NF && !seen[$0]++ { print $0 "\t" date }' > "$DATES"

find maven debian -name '.?*' -prune -o -type d -print | while read -r DIR; do
    {
        cat <<HTML
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>/$DIR/</title>
<link rel="stylesheet" href="/basic.css">
</head><body>
<h1>bad.robot.repo - listing</h1>
<hr/>
<pre>
<a href="../">../</a>
HTML
        # ls leaves out hidden files, and -p marks folders with a trailing slash
        LC_ALL=C ls -1p "$DIR" | awk -v dir="$DIR" -F'\t' '
            NR == FNR { dates[$1] = $2; next }
            $0 != "index.html" {
                printf "<a href=\"%s\">%s</a> <span class=\"timestamp\">%s</span>\n", $0, $0, dates[dir "/" $0]
            }' "$DATES" -
        printf '</pre>\n</body>\n</html>\n'
    } > "$DIR/index.html"
done
