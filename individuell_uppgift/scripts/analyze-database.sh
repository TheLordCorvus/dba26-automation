#!/usr/bin/env bash

# Använd argument 1, om inget anges, använd den angivna filen
logfile="${1:-logs/database.log}"
# report blir variablen med dess sökväg
report="individuell_uppgift/reports/error-report.txt"

# Om loggfil saknas eller inte kan läsas, avbryt scriptet
if [[ ! -f "$logfile" || ! -r "$logfile" ]]; then
	echo "Fel, kan inte läsa loggfilen '$logfile'" >&2
	exit 1
fi

# Skapa mappen reports i individuell_uppgift
mkdir -p individuell_uppgift/reports

# Letar alla ERROR som finns i loggfilen och sparar som report. använder variablerna för report och loggfil
grep -E '^[0-9-]+ [0-9:]+ ERROR ' "$logfile" > "$report"

# Räknar upp antal fel som skrevs i rapportfilen
count=$(wc -l < "$report")
echo "Antal fel i $logfile: $count"

cat "$report"
