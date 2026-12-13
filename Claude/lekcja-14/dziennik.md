# Dziennik strojenia Nginksa — lekcja 14, zadanie 4

**Zasady pomiaru (takie same dla każdego wpisu):**

- adres testowany: `UZUPEŁNIJ, np. http://192.168.56.10/` — zawsze ten sam,
- `./skrypty/pomiar.sh <wariant> <adres>`: 3 przebiegi `test_server.sh`, 2000 żądań na poziom, wynik = mediana,
- porównuję przy konkurencji **100** (`./skrypty/porownaj.sh <przed> <po> 100`),
- cztery metryki: RPS, p95, p99, odsetek błędów,
- **reguła:** jeśli różnica jest mniejsza niż rozrzut trzech przebiegów, to szum, a nie poprawa,
- jedna zmiana na wpis, zmiany się kumulują (wpis 2 startuje z konfiguracji po wpisie 1).

Punkt odniesienia: `wyniki/00-baseline` (zadanie 1).

---

## Wpis 1: `worker_connections` 768 → 8192 i limit deskryptorów

**Data:** UZUPEŁNIJ  
**Wariant:** `wyniki/00-baseline` → `wyniki/01-worker-connections`

**Co zmieniono:**

```nginx
# /etc/nginx/nginx.conf
worker_rlimit_nofile 65535;
events {
    worker_connections 8192;   # było 768
}
```

```bash
sudo systemctl edit nginx      # [Service]  LimitNOFILE=65535
sudo systemctl daemon-reload && sudo nginx -t && sudo systemctl restart nginx
cat /proc/$(pgrep -o -x nginx)/limits | grep 'open files'   # dowód: 65535
```

**Dlaczego:** domyślne 768 połączeń na proces roboczy to sufit liczby jednoczesnych połączeń. Przy wyczerpaniu w `error.log` pojawia się `worker_connections are not enough`, a klienci dostają błędy.

**Wynik:**

WKLEJ wyjście `./skrypty/porownaj.sh wyniki/00-baseline wyniki/01-worker-connections 100`

**Wniosek:** UZUPEŁNIJ, np.:

> Zmiana nie przyniosła poprawy. Różnica RPS (…%) mieści się w rozrzucie trzech przebiegów (…%). Powód: w teście jest najwyżej 400 jednoczesnych połączeń, a stary sufit wynosił 768 × (liczba rdzeni), więc limit połączeń nie był wąskim gardłem. Zmianę zostawiam, bo daje zapas na większy ruch, ale nie wpływa ona na wynik tego testu.

---

## Wpis 2: ZMIANA 2 (wybierz jedną)

**Data:** UZUPEŁNIJ  
**Wariant:** `wyniki/01-worker-connections` → `wyniki/02-…`

**Wariant A — jeśli masz reverse proxy do aplikacji (upstream): keepalive do upstreamu**

```nginx
upstream aplikacja {
    server 127.0.0.1:8080;
    keepalive 64;
}
location / {                       # ta lokalizacja, którą testujesz
    proxy_pass http://aplikacja;
    proxy_http_version 1.1;        # bez tego keepalive NIE działa
    proxy_set_header Connection "";
}
```

Dlaczego: bez keepalive Nginx otwiera nowe połączenie TCP do backendu przy każdym żądaniu (HTTP/1.0, `Connection: close`). To koszt czasu i ryzyko wyczerpania portów efemerycznych.

**Wariant B — jeśli serwujesz tylko statyczne pliki: buforowanie logu dostępu**

```nginx
# kontekst http
access_log /var/log/nginx/access.log combined buffer=64k flush=5s;
```

Dlaczego: bez bufora każde żądanie to osobny zapis do pliku logu. Przy tysiącach RPS to tysiące operacji zapisu na sekundę.

**Wynik:**

WKLEJ wyjście `porownaj.sh`

**Wniosek:** UZUPEŁNIJ

---

## Wpis 3: kompresja gzip i cache statyki

**Data:** UZUPEŁNIJ  
**Wariant:** `wyniki/02-…` → `wyniki/03-gzip-cache`

**Co zmieniono:**

```nginx
# kontekst http
gzip on;
gzip_comp_level 4;
gzip_min_length 1024;
gzip_types text/plain text/css application/json application/javascript text/xml image/svg+xml;

# kontekst server
location ~* \.(jpg|jpeg|png|gif|svg|webp|css|js|woff2)$ {
    expires 30d;
    add_header Cache-Control "public, immutable";
    access_log off;
}
```

Dowód, że działa (choć `ab` tego nie użyje):

```bash
curl -sI -H 'Accept-Encoding: gzip' http://ADRES/ | grep -i content-encoding
curl -sI http://ADRES/plik.css | grep -i cache-control
```

**Dlaczego:** kompresja zmniejsza transfer tekstu kilkukrotnie, a `Cache-Control` pozwala przeglądarce nie pobierać ponownie statyki.

**Wynik:**

WKLEJ wyjście `porownaj.sh`

**Wniosek:** UZUPEŁNIJ, np.:

> Zmiana nie przyniosła poprawy w tym teście, różnica w granicach szumu. Powód: `ab` nie wysyła nagłówka `Accept-Encoding: gzip`, więc serwer nie kompresuje odpowiedzi. `ab` nie ma też pamięci podręcznej, więc `Cache-Control` niczego nie zmienia. Zmiana pomoże prawdziwym przeglądarkom, ale ten test tego nie zmierzy. Żeby to zmierzyć, trzeba by testować z nagłówkiem `-H 'Accept-Encoding: gzip'`.

---

## Podsumowanie

| Wpis | Zmiana | RPS przed → po | p95 przed → po | Werdykt |
|---|---|---|---|---|
| 1 | worker_connections + nofile | … → … | … → … | … |
| 2 | … | … → … | … → … | … |
| 3 | gzip + cache statyki | … → … | … → … | … |
