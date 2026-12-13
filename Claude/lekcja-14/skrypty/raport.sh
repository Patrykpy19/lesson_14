#!/bin/bash
# raport.sh - buduje raport.md dla zadania 1: raport z median + rozrzut + opis środowiska.
#
# Uruchamiaj na maszynie z GENERATOREM, z katalogu lekcja-14:
#   ./skrypty/raport.sh wyniki/00-baseline uzytkownik@192.168.56.10 > raport.md
# Drugi argument (SSH do serwera) służy tylko do odczytania wersji Nginksa i parametrów serwera.
set -euo pipefail

KATALOG="${1:?podaj katalog wariantu, np. wyniki/00-baseline}"
SUT="${2:?podaj użytkownik@adres serwera, np. kurs@192.168.56.10}"
PROG_P95="${3:-400}"
SKRYPTY="$(cd "$(dirname "$0")" && pwd)"
SUT_IP="${SUT#*@}"

[[ -r "$KATALOG/mediana.csv" ]] || { echo "brak $KATALOG/mediana.csv - najpierw pomiar.sh" >&2; exit 1; }

# 1. Raport z lekcji, policzony na medianach z trzech przebiegów
"$SKRYPTY/generate_report.sh" "$KATALOG/mediana.csv" "$PROG_P95"

# 2. Jak bardzo różniły się przebiegi
echo
echo "## Powtarzalność pomiaru"
echo
echo "Wartości w tabeli wyników to **mediany z trzech przebiegów**. Pliki źródłowe:"
echo
for f in "$KATALOG"/wyniki-*.csv; do echo "- \`$f\`"; done
echo
echo "| Konkurencja | Rozrzut RPS | Rozrzut p95 |"
echo "|---|---|---|"
awk -F, 'NR > 1 { printf "| %s | %s%% | %s%% |\n", $1, $10, $11 }' "$KATALOG/mediana.csv"
echo
echo "Rozrzut = (największy − najmniejszy wynik) / mediana. Powyżej 10% środowisko uznaje się za niestabilne."

# 3. Środowisko
echo
echo "## Środowisko testu"
echo
echo "### Serwer (SUT): \`$SUT_IP\`"
echo
echo '```'
ssh "$SUT" 'nginx -v 2>&1; echo "system: $(. /etc/os-release; echo $PRETTY_NAME)"; echo "rdzenie: $(nproc)"; free -h | awk "/^Mem:/ {print \"pamięć: \" \$2}"; echo "worker_connections: $(grep -h worker_connections /etc/nginx/nginx.conf | tr -s " " | sed "s/^ //")"' \
    || echo "(nie udało się połączyć przez SSH - uzupełnij ręcznie)"
echo '```'
echo
echo "### Generator obciążenia: \`$(hostname)\`"
echo
echo '```'
ab -V | head -1
echo "system: $(. /etc/os-release; echo "$PRETTY_NAME")"
echo "rdzenie: $(nproc)"
free -h | awk '/^Mem:/ {print "pamięć: " $2}'
echo "ping do SUT: $(ping -c 5 -q "$SUT_IP" 2>/dev/null | awk -F/ '/^rtt/ {print $5 " ms (średnio)"}')"
echo '```'
echo
echo "### Połączenie generatora z SUT"
echo
echo "- **Sposób połączenia**: UZUPEŁNIJ, np. dwie maszyny wirtualne VirtualBox, sieć wewnętrzna (intnet), ten sam laptop-host"
echo "- **Parametry testu**: \`ab -k\`, 2000 żądań na poziom, poziomy konkurencji 10-400, rozgrzewka 500 żądań"
echo "- **Uwagi**: UZUPEŁNIJ, np. czy coś innego działało w tle"
