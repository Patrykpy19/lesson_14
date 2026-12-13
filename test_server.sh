#!/bin/bash
# Użycie: ./test_server.sh [adres] [liczba_zadan_na_krok]
set -uo pipefail
URL="${1:-http://localhost/}"; ZADANIA="${2:-2000}"
POZIOMY=(10 25 50 100 200 400)
TS=$(date +%Y%m%d-%H%M%S); WYNIKI="wyniki-$TS.csv"; SUROWE="surowe-$TS"
command -v ab >/dev/null || { echo "brak ab: sudo apt install apache2-utils" >&2; exit 1; }
mkdir -p "$SUROWE"
echo "konkurencja,zadania,czas_s,rps,p50_ms,p95_ms,p99_ms,nieudane,non2xx" > "$WYNIKI"
ab -k -n 500 -c 10 "$URL" >/dev/null 2>&1
# rozgrzewka
for c in "${POZIOMY[@]}"; do
plik="$SUROWE/ab-c$c.txt"
ab -k -n "$ZADANIA" -c "$c" "$URL" > "$plik" 2>&1
czas=$(awk '/^Time taken for tests:/ {print $5}' "$plik")
rps=$(awk '/^Requests per second:/ {print $4}' "$plik")
nieud=$(awk '/^Failed requests:/ {print $3}' "$plik")
non2=$(awk '/^Non-2xx responses:/ {print $3}' "$plik")
p50=$(awk '/^ 50%/ {print $2}' "$plik"); p95=$(awk '/^ 95%/ {print $2}' "$plik")
p99=$(awk '/^ 99%/ {print $2}' "$plik")
: "${czas:=0}" "${rps:=0}" "${nieud:=0}" "${non2:=0}" "${p50:=0}" "${p95:=0}" "${p99:=0}"
echo "$c,$ZADANIA,$czas,$rps,$p50,$p95,$p99,$nieud,$non2" >> "$WYNIKI"
printf 'c=%s RPS=%s p95=%sms błędy=%s\n' "$c" "$rps" "$p95" "$nieud"
sleep 5
# opadnięcie TIME_WAIT
done
column -s, -t "$WYNIKI"
