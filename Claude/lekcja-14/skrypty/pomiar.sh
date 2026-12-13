#!/bin/bash
# pomiar.sh - jeden "wariant" konfiguracji = trzy identyczne przebiegi test_server.sh + mediana.
# Wszystko ląduje w wyniki/<nazwa>/: 3 pliki CSV, 3 katalogi surowe-*, mediana.csv.
#
# Uruchamiaj na maszynie z GENERATOREM (nie na serwerze!), z katalogu lekcja-14:
#   ./skrypty/pomiar.sh 00-baseline http://192.168.56.10/
#   ./skrypty/pomiar.sh 01-worker-connections http://192.168.56.10/
set -euo pipefail

NAZWA="${1:?podaj nazwę wariantu, np. 00-baseline}"
URL="${2:?podaj adres serwera, np. http://192.168.56.10/}"
ZADANIA="${3:-2000}"
PRZERWA="${PRZERWA:-60}"        # sekundy między przebiegami - tyle trwa TIME_WAIT

SKRYPTY="$(cd "$(dirname "$0")" && pwd)"
KATALOG="wyniki/$NAZWA"

if [[ -e "$KATALOG" ]]; then
    echo "$KATALOG już istnieje - nie nadpisuję starych wyników" >&2
    exit 1
fi
mkdir -p "$KATALOG"
cd "$KATALOG"

for i in 1 2 3; do
    echo "=== $NAZWA: przebieg $i z 3 ==="
    "$SKRYPTY/test_server.sh" "$URL" "$ZADANIA"
    if [[ $i -lt 3 ]]; then
        echo "Czekam ${PRZERWA} s, żeby opadły gniazda TIME_WAIT..."
        sleep "$PRZERWA"
    fi
done

"$SKRYPTY/mediana.sh" wyniki-*.csv > mediana.csv
echo
echo "=== Mediany z 3 przebiegów ($KATALOG/mediana.csv) ==="
column -s, -t mediana.csv 2>/dev/null || cat mediana.csv
