#!/bin/bash
# porownaj.sh - porównuje dwa warianty przy JEDNYM poziomie konkurencji
# i wypisuje gotową tabelę "przed / po" do dziennik.md.
#
# Użycie: ./skrypty/porownaj.sh wyniki/00-baseline wyniki/01-worker-connections [konkurencja]
#
# Reguła oceny (z lekcji): różnica mniejsza niż rozrzut trzech przebiegów to SZUM, nie poprawa.
set -euo pipefail

PRZED="${1:?podaj katalog wariantu PRZED}/mediana.csv"
PO="${2:?podaj katalog wariantu PO}/mediana.csv"
C="${3:-100}"

for f in "$PRZED" "$PO"; do
    [[ -r "$f" ]] || { echo "brak pliku $f" >&2; exit 1; }
done

awk -F, -v c="$C" '
FNR == 1 || $1 != c { next }
{
    i = (FILENAME == ARGV[1]) ? 1 : 2            # 1 = przed, 2 = po
    rps[i] = $4; p95[i] = $6; p99[i] = $7
    bledy[i] = ($8 + $9) / $2 * 100              # odsetek błędów w %
    rr[i] = $10; rp[i] = $11                     # rozrzut RPS i p95 w %
    jest[i] = 1
}
function zmiana(a, b) { return (a > 0) ? (b - a) / a * 100 : 0 }
function wieksza(a, b) { return (a > b) ? a : b }
END {
    if (!jest[1] || !jest[2]) { print "brak konkurencji " c " w którymś pliku" > "/dev/stderr"; exit 1 }

    print "Porównanie przy konkurencji " c " (mediany z 3 przebiegów):"
    print ""
    print "| Metryka | Przed | Po | Zmiana |"
    print "|---|---|---|---|"
    printf "| RPS | %.1f | %.1f | %+.1f%% |\n", rps[1], rps[2], zmiana(rps[1], rps[2])
    printf "| p95 [ms] | %d | %d | %+.1f%% |\n", p95[1], p95[2], zmiana(p95[1], p95[2])
    printf "| p99 [ms] | %d | %d | %+.1f%% |\n", p99[1], p99[2], zmiana(p99[1], p99[2])
    printf "| Odsetek błędów | %.2f%% | %.2f%% | |\n", bledy[1], bledy[2]
    print ""

    szum_rps = wieksza(rr[1], rr[2])
    szum_p95 = wieksza(rp[1], rp[2])
    printf "Szum (największy rozrzut 3 przebiegów): RPS %.1f%%, p95 %.1f%%\n", szum_rps, szum_p95

    d_rps = zmiana(rps[1], rps[2])
    d_p95 = zmiana(p95[1], p95[2])
    lepiej = (d_rps > szum_rps) || (-d_p95 > szum_p95)
    gorzej = (-d_rps > szum_rps) || (d_p95 > szum_p95) || (bledy[2] > bledy[1])

    if (lepiej && !gorzej)      print "Sugerowany wniosek: POPRAWA - różnica większa niż szum."
    else if (gorzej && !lepiej) print "Sugerowany wniosek: POGORSZENIE - różnica większa niż szum."
    else if (lepiej && gorzej)  print "Sugerowany wniosek: WYNIK MIESZANY - jedna metryka lepsza, inna gorsza."
    else                        print "Sugerowany wniosek: zmiana nie przyniosła poprawy (różnica w granicach szumu)."
}' "$PRZED" "$PO"
