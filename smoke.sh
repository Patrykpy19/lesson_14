#!/bin/bash
# smoke.sh - szybka weryfikacja odpowiedzi serwera. Użycie: ./smoke.sh [adres]
set -uo pipefail
# bez -e: chcemy wykonać WSZYSTKIE sprawdzenia
BAZA="${1:-https://sklep.local/}"; LIMIT=5; bledy=0
przypadki=(
# "ścieżka|oczekiwany_kod|opis"
"/|200|strona główna"
"/zdrowie|200|endpoint zdrowia"
"/nie-ma-takiej-strony|404|brak zasobu"
"/api/produkty|200|API katalogu"
)
sprawdz() {
local sciezka="$1" oczek="$2" opis="$3" kod czas
read -r kod czas < <(curl -s -o /dev/null --connect-timeout 2 --max-time "$LIMIT" \
-w '%{http_code} %{time_total}' "${BAZA}${sciezka}") || true
if [[ "$kod" == "$oczek" ]]; then
printf ' OK
%-28s %s (%s s) - %s\n' "$sciezka" "$kod" "$czas" "$opis"
else
printf ' BŁĄD %-28s otrzymano %s, oczekiwano %s - %s\n' "$sciezka" "$kod" "$oczek" "$opis"
>&2
bledy=$((bledy + 1))
fi
}
sprawdz_naglowek() {
local sciezka="$1" nagl="$2" wzor="$3" w
w="$(curl -sI --max-time "$LIMIT" "${BAZA}${sciezka}" | grep -i "^${nagl}:" | tr -d '\r' | cut -
d' ' -f2-)"
if [[ "$w" == *"$wzor"* ]]; then printf ' OK
nagłówek %-14s %s\n' "$nagl" "$w"
else printf ' BŁĄD nagłówek %-14s "%s", oczekiwano "%s"\n' "$nagl" "$w" "$wzor" >&2;
bledy=$((bledy+1)); fi
}
echo "Test dymny: $BAZA ($(date '+%F %T'))"
for p in "${przypadki[@]}"; do IFS='|' read -r s k o <<< "$p"; sprawdz "$s" "$k" "$o"; done
sprawdz_naglowek "/" "Content-Type" "text/html"
sprawdz_naglowek "/" "Server" "nginx"
if (( bledy == 0 )); then echo "WYNIK: wszystko zaliczone"; exit 0
else echo "WYNIK: błędów: $bledy" >&2; exit 1; fi
