# Raport z testu wydajności serwera WWW

- **Data wykonania**: 2026-12-14 00:23:15
- **Maszyna testowa**: patryk-GL62M-7RDX, 4 rdzeni, 31Gi RAM
- **Plik danych**: `mediana.csv`
- **Kryterium zaliczenia**: p95 poniżej 400 ms przy zerowej liczbie błędów

## Wyniki pomiarów

| Konkurencja | RPS | p50 [ms] | p95 [ms] | p99 [ms] | Błędy | Ocena |
|---|---|---|---|---|---|---|
| 10 | 85623,0 | 0 | 0 | 0 | 2000 | NIEZALICZONY |
| 25 | 89059,0 | 0 | 0 | 0 | 2000 | NIEZALICZONY |
| 50 | 80163,0 | 0 | 0 | 0 | 2000 | NIEZALICZONY |
| 100 | 63367,0 | 0 | 0 | 0 | 2000 | NIEZALICZONY |
| 200 | 54799,0 | 0 | 0 | 0 | 2000 | NIEZALICZONY |
| 400 | 41407,0 | 0 | 0 | 0 | 2000 | NIEZALICZONY |

## Wnioski automatyczne

- Maksymalna zmierzona przepustowość: **89059,0 RPS** przy konkurencji 25.
- **Żaden** poziom konkurencji nie spełnił kryterium p95 < 400 ms.
- Pierwsze błędy pojawiły się przy konkurencji **10** - to punkt załamania.
- Przepustowość przy najwyższej konkurencji spadła o 54% względem maksimum - system jest za punktem załamania.

## Zalecenia

1. Za pojemność operacyjną przyjmij konkurencję o jeden poziom niższą od najwyższej zaliczonej.
2. Powtórz pomiar trzykrotnie i porównaj mediany, zanim uznasz wynik za wiążący.
3. Przed zmianą konfiguracji zapisz obecne wartości jako punkt odniesienia (baseline).

## Środowisko testu

### Serwer (SUT)
- Nginx: nginx/1.24.0 (Ubuntu)
- System: Linux Mint 
- Rdzenie: 4
- Pamięć:
               total        used        free      shared  buff/cache   available
Mem:            31Gi       6,4Gi        18Gi       166Mi       6,7Gi        24Gi
Swap:          2,0Gi          0B       2,0Gi


### Generator obciążenia
- ab: 
This is ApacheBench, Version 2.3 <$Revision: 1903618 $>
Copyright 1996 Adam Twiss, Zeus Technology Ltd, http://www.zeustech.net/
Licensed to The Apache Software Foundation, http://www.apache.org/

- Rdzenie: 4
- Pamięć:
               total        used        free      shared  buff/cache   available
Mem:            31Gi       6,4Gi        18Gi       167Mi       6,7Gi        24Gi
Swap:          2,0Gi          0B       2,0Gi


### Połączenie
- ta sama maszyna
