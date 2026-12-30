#!/usr/bin/env bash

# 1. Setup
set -euo pipefail
export LC_ALL=C
start=$EPOCHREALTIME
target="bad.horse"
outfile="lyrics.txt"

# 2. Check that traceroute exists
if ! command -v traceroute >/dev/null; then
    echo "Fel: traceroute saknas." >&2
    exit 1
fi

# 3. Run traceroute
echo "Kör traceroute -m 60 $target ..."
if ! output=$(traceroute -m 60 "$target"); then
    echo "Fel: traceroute misslyckades. $outfile ändrades inte." >&2
    exit 1
fi

# 4. Count network hops
hops=$(awk '$1 ~ /^[0-9]+$/ { n++ } END { print n+0 }' <<< "$output")

# 5. Extract the names that form the lyrics
if ! names=$(awk '
    NR == 1 {                      # header: destination IP
        dest = $4
        gsub(/[(),]/, "", dest)
        prefix = dest
        sub(/[0-9]+$/, "", prefix) # e.g. 162.252.205.
        next
    }
    $1 ~ /^[0-9]+$/ {              # one line per hop
        name = ""; addr = ""
        for (i = 3; i <= NF; i++) {
            if ($i ~ /^\([0-9.]+\)$/) {
                name = $(i-1)
                addr = substr($i, 2, length($i) - 2)
                break
            }
        }
        if (prefix != "" && index(addr, prefix) == 1) {
            if (!started && missing) bad = 1   # gap before the start
            if (name == addr) bad = 1          # DNS name missing
            else if (name != "o_o") print name # o_o is not text
            started = 1
            if (addr == dest) reached = 1
        } else if (started) {
            bad = 1                            # gap inside the lyrics
        }
        missing = (addr == "")
    }
    END { if (bad || !reached) exit 1 }
' <<< "$output"); then
    echo "Fel: ofullständigt resultat. $outfile ändrades inte." >&2
    exit 1
fi

# 6. Turn names into text and save
sed -E "s/-(s|ll|re)(\.|\$)/'\1\2/g; s/\./ /g" <<< "$names" > "$outfile"

# 7. Show the summary
lines=$(wc -l < "$outfile")
runtime=$(awk -v a="$start" -v b="$EPOCHREALTIME" 'BEGIN { printf "%.2f", b - a }')

echo "Antal nätverkshopp: $hops"
echo "Antal extraherade textrader: $lines"
echo "Total körtid: $runtime sekunder"

## This script was made by Claude.ai
