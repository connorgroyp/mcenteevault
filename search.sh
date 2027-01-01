#!/bin/sh
# Searches the transcripts in this folder. It only reads them: it changes nothing and never goes online.
#
#   sh search.sh [-s] [-t] [-o] [--from DATE] [--to DATE] [--on DATE] [--lines [--skip N]] ['WORDS']
#   sh search.sh [-s] [-t] [-o] [--from DATE] [--to DATE] [--on DATE] --full [--page N]
#
# WORDS is an extended regular expression, matched as whole words in any case: 'housing|rent|mortgages?'
# Without --lines it counts the matches in each video. With --lines it prints them, up to 50 at a time.
# Without WORDS it lists the videos the flags allow.
# A line can name its speaker, like {McEntee}. With a question mark, {McEntee?}, the name is a guess. Names are never searched.
# --full lists them with their length in words and pages. With --page it prints that page of their full text.

fail() { echo "ERROR: $1"; exit 1; }
need() { [ "$2" -ge 2 ] || fail "$1 needs a value"; }

# Turns MM-DD-YYYY, MM-YYYY or YYYY into its first and last day, as YYYYMMDD YYYYMMDD.
days() {
    printf '%s\n' "$1" | awk -F- '
        function last(m, y) { return m == 2 ? ((y % 4 == 0 && y % 100 != 0) || y % 400 == 0 ? 29 : 28) : (m == 4 || m == 6 || m == 9 || m == 11) ? 30 : 31 }
        /^[0-9][0-9][0-9][0-9]$/ { print $1 "0101", $1 "1231"; next }
        /^[0-9][0-9]?-[0-9][0-9][0-9][0-9]$/ && $1 >= 1 && $1 <= 12 { printf "%04d%02d01 %04d%02d%02d\n", $2, $1, $2, $1, last($1, $2); next }
        /^[0-9][0-9]?-[0-9][0-9]?-[0-9][0-9][0-9][0-9]$/ && $1 >= 1 && $1 <= 12 && $2 >= 1 && $2 <= last($1, $3) { d = sprintf("%04d%02d%02d", $3, $1, $2); print d, d }'
}

kinds= from=0 to=99999999 lines= skip=0 words= full= page=
while [ $# -gt 0 ]; do
    case $1 in
        -s) kinds="$kinds stream" ;;
        -t) kinds="$kinds tiktok tiktok-other-sound" ;;
        -o) kinds="$kinds interview" ;;
        --from|--to|--on)
            need "$1" $#
            range=$(days "$2"); [ -n "$range" ] || fail "$2 isn't a real date in MM-DD-YYYY, MM-YYYY or YYYY"
            case $1 in --from|--on) from=${range% *} ;; esac
            case $1 in --to|--on) to=${range#* } ;; esac
            shift ;;
        --lines) lines=1 ;;
        --skip) need "$1" $#; case $2 in *[!0-9]*|'') fail "--skip needs a number" ;; esac; skip=$2; shift ;;
        --full) full=1 ;;
        --page) need "$1" $#; case $2 in *[!0-9]*|''|0) fail "--page needs a number from 1" ;; esac; page=$2; shift ;;
        -*) fail "unknown flag $1" ;;
        *) [ -z "$words" ] || fail "put all the words in one pair of quotes"; words=$1 ;;
    esac
    shift
done
[ -z "$page" ] || [ -n "$full" ] || fail "--page only works with --full"
[ -z "$full" ] || [ -z "$words$lines" ] || fail "--full reads everything, so leave out the words and --lines"
[ "$from" -le "$to" ] || fail "the from date is later than the to date"

cd "$(dirname "$0")" && [ -f index.csv ] || fail "index.csv is missing from this folder"

# The rows of index.csv that the flags allow.
rows=$(LC_ALL=C awk -v kinds="$kinds " -v from="$from" -v to="$to" '
    NR > 1 {
        n = split($0, part, ","); day = substr($0, 1, 10); gsub(/-/, "", day)
        if ((kinds == " " || index(kinds, " " part[n - 1] " ")) && day + 0 >= from && day + 0 <= to) print
    }' index.csv)
[ -n "$rows" ] || { echo "NO VIDEOS: none fit these flags."; exit 0; }
if [ -n "$full" ]; then
    # Every transcript line, cut into pages of about 24,000 characters.
    printf '%s\n' "$rows" | grep -oE 'transcripts/[^,"]+\.md' | xargs grep -nH '^\[' | LC_ALL=C awk -v want="$page" '
        BEGIN { pages = 1 }
        {
            if (size && size + length($0) > 24000) { pages++; size = 0 }
            size += length($0) + 1
            if (want) { if (pages == want) print; next }
            f = substr($0, 1, index($0, ":") - 1); if (!(f in count)) { order[++videos] = f }
            n = NF - 1
            if (match($0, /\] \{[^}]*\} /)) n -= split(substr($0, RSTART + 2, RLENGTH - 3), part, " ")  # not the name
            count[f] += n; words += n
        }
        END {
            if (want) { print (want > pages ? "NO SUCH PAGE: there are " pages : "PAGE: " want " of " pages); exit }
            for (i = 1; i <= videos && i <= 100; i++) print count[order[i]] " words\t" order[i]
            print "TOTAL: " videos " videos, " words " words, " pages " pages" (videos > 100 ? " (first 100 videos shown)" : "")
        }'
    exit 0
fi
if [ -z "$words" ]; then
    printf '%s\n' "$rows" | awk '{ if (NR <= 100) print } END { print "TOTAL: " NR " videos" (NR > 100 ? ", first 100 shown" : "") }'
    exit 0
fi

echo x | grep -Eiqw -e "$words" 2>/dev/null; [ $? -le 1 ] || fail "the words aren't a valid regular expression"
hits=$(printf '%s\n' "$rows" | grep -oE 'transcripts/[^,"]+\.md' | xargs grep -EinwH -e "$words" 2>/dev/null | grep -E '^[^:]+:[0-9]+:\[')
if printf '%s\n' "$hits" | grep -q '\] {'; then
    # Lines can name their speaker, like {McEntee?}. Keep only those whose spoken words match, not just the name.
    keep=$(printf '%s\n' "$hits" | sed 's/^[^[]*\[[0-9:]*\] //; s/^{[^}]*} //' | grep -Einw -e "$words" | cut -d: -f1)
    hits=$({ printf '%s\n' "$keep"; echo ==; printf '%s\n' "$hits"; } | LC_ALL=C awk '$0 == "==" && !body { body = 1; next } !body { keep[$1] = 1; next } ++n in keep')
fi
[ -n "$hits" ] || { echo "NO MATCHES in $(printf '%s\n' "$rows" | grep -c .) videos."; exit 0; }

if [ -n "$lines" ]; then
    printf '%s\n' "$hits" | awk -v skip="$skip" '
        NR > skip && shown < 50 && size < 24000 { print; shown++; size += length($0) }
        END { print "SHOWN: " (shown ? skip + 1 " to " skip + shown : "none") " of " NR " lines" }'
else
    # One line for each video with a match: the number of matching lines, then its row in index.csv.
    { printf '%s\n' "$hits" | cut -d: -f1 | uniq -c; printf '%s\n' "$rows"; } | LC_ALL=C awk '
        /^ *[0-9]+ transcripts\// { count[$2] = $1; total += $1; videos++; next }
        match($0, /transcripts\/[^,"]+\.md/) { f = substr($0, RSTART, RLENGTH); if (f in count) print count[f] "\t" $0 }
        END { print "TOTAL: " total " lines in " videos " videos" }' 
fi
