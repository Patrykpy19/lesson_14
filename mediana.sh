#!/bin/bash
# mediana.sh - łączy TRZY pliki CSV z test_server.sh w jeden.
# Dla każdego poziomu konkurencji i każdej kolumny bierze medianę z trzech przebiegów.
# Dopisuje dwie kolumny z rozrzutem (w %), żeby było widać, ile wynosi "szum".
#
# Użycie: ./mediana.sh wyniki-1.csv wyniki-2.csv wyniki-3.csv > mediana.csv
#
# Mediana z trzech liczb = suma - największa - najmniejsza (zostaje środkowa).
# Rozrzut = (największa - najmniejsza) / mediana * 100%.
set -euo pipefail

(( $# == 3 )) || { echo "podaj dokładnie trzy pliki CSV" >&2; exit 1; }

awk -F, '
FNR == 1 {                                   # nagłówek: wypisz raz, z dwiema nowymi kolumnami
    if (NR == 1) print $0 ",rozrzut_rps_proc,rozrzut_p95_proc"
    next
}
{
    c = $1                                   # poziom konkurencji = klucz wiersza
    if (!(c in byl)) { byl[c] = 1; kolejnosc[++ile] = c }
    nr = ++licznik[c]                        # który to przebieg dla tego poziomu (1, 2 albo 3)
    for (k = 1; k <= NF; k++) v[c, k, nr] = $k + 0
    kolumny = NF
}
function mediana(a, b, x,   mx, mn) {
    mx = a; if (b > mx) mx = b; if (x > mx) mx = x
    mn = a; if (b < mn) mn = b; if (x < mn) mn = x
    return a + b + x - mx - mn
}
function rozrzut(a, b, x,   mx, mn, m) {
    mx = a; if (b > mx) mx = b; if (x > mx) mx = x
    mn = a; if (b < mn) mn = b; if (x < mn) mn = x
    m = mediana(a, b, x)
    return (m > 0) ? (mx - mn) / m * 100 : 0
}
END {
    for (i = 1; i <= ile; i++) {
        c = kolejnosc[i]
        if (licznik[c] != 3) { print "brak 3 pomiarów dla konkurencji " c > "/dev/stderr"; exit 1 }
        linia = ""
        for (k = 1; k <= kolumny; k++)
            linia = linia (k > 1 ? "," : "") mediana(v[c,k,1], v[c,k,2], v[c,k,3])
        # kolumna 4 = RPS, kolumna 6 = p95
        linia = linia sprintf(",%.1f,%.1f", rozrzut(v[c,4,1], v[c,4,2], v[c,4,3]),
                                            rozrzut(v[c,6,1], v[c,6,2], v[c,6,3]))
        print linia
    }
}' "$@"
