# Lekcja 14 — punkt odniesienia i dziennik strojenia

## Zawartość

| Ścieżka | Co to jest |
|---|---|
| `skrypty/test_server.sh` | pomiar `ab` przy konkurencji 10–400 → CSV + surowe wyjścia (z lekcji) |
| `skrypty/generate_report.sh` | CSV → raport w Markdownie (z lekcji) |
| `skrypty/mediana.sh` | 3 pliki CSV → 1 plik z medianami i rozrzutem |
| `skrypty/pomiar.sh` | 3 przebiegi `test_server.sh` + mediana, w `wyniki/<wariant>/` |
| `skrypty/raport.sh` | raport z median + rozrzut + opis środowiska → `raport.md` |
| `skrypty/porownaj.sh` | tabela „przed / po” dla dwóch wariantów → do `dziennik.md` |
| `wyniki/` | surowe dane wszystkich pomiarów |
| `raport.md` | zadanie 1: punkt odniesienia |
| `dziennik.md` | zadanie 4: dziennik strojenia |

## Topologia

Generator obciążenia (`ab`) działa na **osobnej maszynie** niż serwer (SUT). Wszystkie skrypty uruchamia się na generatorze, z katalogu `lekcja-14`.

## Zadanie 1 — punkt odniesienia

```bash
./skrypty/pomiar.sh 00-baseline http://ADRES_SERWERA/
./skrypty/raport.sh wyniki/00-baseline uzytkownik@ADRES_SERWERA > raport.md
# uzupełnij w raport.md linie oznaczone UZUPEŁNIJ
git add . && git commit -m "Lekcja 14: punkt odniesienia serwera (3 przebiegi, mediany)"
```

## Zadanie 4 — dziennik strojenia

Dla każdej z trzech zmian:

```bash
# na serwerze: kopia, zmiana, sprawdzenie, przeładowanie
sudo cp /etc/nginx/nginx.conf /etc/nginx/nginx.conf.bak.$(date +%F-%H%M)
sudo nano /etc/nginx/nginx.conf
sudo nginx -t && sudo systemctl reload nginx

# na generatorze: pomiar i porównanie z poprzednim wariantem
./skrypty/pomiar.sh 01-worker-connections http://ADRES_SERWERA/
./skrypty/porownaj.sh wyniki/00-baseline wyniki/01-worker-connections 100
# wynik wklej do dziennik.md, dopisz wniosek, commit
```
