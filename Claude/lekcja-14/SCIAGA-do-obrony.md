# Ściąga do obrony — lekcja 14, zadania 1 i 4

(Ten plik jest dla Ciebie, nie musisz go commitować.)

## Krok po kroku

1. **Dwie maszyny.** Serwer z Nginksem (SUT) i druga maszyna z `ab` (generator). Na generatorze: `sudo apt install apache2-utils`. Sprawdź, czy serwer odpowiada: `curl -I http://ADRES/`.
2. **Skopiuj katalog `lekcja-14` do swojego repozytorium** i nadaj prawa: `chmod +x skrypty/*.sh`.
3. **Zadanie 1:** `./skrypty/pomiar.sh 00-baseline http://ADRES/` (około 5–10 minut), potem `./skrypty/raport.sh wyniki/00-baseline user@ADRES > raport.md`. Uzupełnij linie `UZUPEŁNIJ` i zrób commit.
4. **Zadanie 4:** zmiana na serwerze → `nginx -t` → `reload` → `pomiar.sh 01-…` → `porownaj.sh` → wpis w `dziennik.md`. Potem tak samo dla 02 i 03.
5. **Nie edytuj wyników ręcznie** i nie usuwaj „brzydkich” przebiegów. Jeśli coś poszło źle, zrób nowy wariant pod nową nazwą (`pomiar.sh` nie nadpisze starego katalogu).

## Co możesz usłyszeć i co odpowiedzieć

**Po co trzy przebiegi, a nie jeden?**
Pojedynczy wynik może zakłócić coś w tle (cron, kopia zapasowa, inna maszyna wirtualna). Z trzech biorę medianę, czyli środkowy wynik. Jeden skrajny przebieg na nią nie wpływa.

**Czemu mediana, a nie średnia?**
Średnią psuje jedna wartość odstająca. Mediana z trzech to po prostu środkowa liczba. W `mediana.sh` liczę ją jako sumę minus największą minus najmniejszą.

**Co to jest rozrzut i po co?**
(największy − najmniejszy) / mediana. Mówi, jak bardzo różnią się wyniki tej samej konfiguracji. To jest szum. Jeśli zmiana konfiguracji daje mniejszą różnicę niż szum, nie mogę twierdzić, że coś poprawiła.

**Dlaczego generator jest na innej maszynie?**
Na tej samej maszynie `ab` zabiera procesor Nginksowi, a ruch przez `localhost` omija kartę sieciową. Wynik nic by wtedy nie mówił.

**Po co opis środowiska?**
Żeby za pół roku wiedzieć, czy porównuję to samo: ta sama wersja Nginksa, te same rdzenie, ta sama sieć. Bez tego porównanie z nowym pomiarem nie ma sensu.

**Dlaczego porównujesz przy konkurencji 100?**
Muszę wybrać jeden punkt, żeby porównanie było uczciwe i zawsze takie samo. 100 to poziom średni: serwer już pracuje, ale jeszcze się nie załamuje.

**Jakie cztery metryki i dlaczego te?**
RPS (ile serwer przerabia), p95 i p99 (jak wolni są ci pechowi użytkownicy) i odsetek błędów. Sam RPS nic nie mówi. Szybkie zwracanie błędów też daje wysoki RPS.

**Dlaczego jedna zmiana na raz?**
Gdybym zmienił trzy rzeczy naraz i wynik się poprawił, nie wiedziałbym, która pomogła, a która zaszkodziła.

**Dlaczego zmiana X nie dała poprawy?**
- *worker_connections:* test ma najwyżej 400 połączeń, a stary limit to 768 na każdy rdzeń. Limit nie był wąskim gardłem.
- *gzip:* `ab` nie wysyła `Accept-Encoding: gzip`, więc serwer w ogóle nie kompresuje.
- *Cache-Control:* `ab` nie ma pamięci podręcznej, więc go ignoruje.

„Zmiana nie przyniosła poprawy” to też wynik. Dzięki niemu nie przypisuję zmianie zasług, których nie ma.

**Co robi `sleep 5` / przerwa 60 s?**
Po zamknięciu połączenia port zostaje w stanie TIME_WAIT przez 60 s. Bez przerwy następny pomiar mógłby wystartować z zajętymi portami.

**Co robi `-k` w `ab`?**
Keep-alive, czyli jedno połączenie TCP na wiele żądań. Bez niego mierzyłbym głównie koszt otwierania połączeń.

## Uwaga do wyników

`ab` podaje percentyle w pełnych milisekundach. Przy bardzo szybkim serwerze (p95 = 1–3 ms) rozrzut p95 wychodzi np. 100%, bo to różnica między 1 a 2 ms. To nie błąd skryptu, tylko zbyt mała rozdzielczość. Na obronie możesz powiedzieć, że przy tak małych czasach bardziej miarodajny jest RPS.
