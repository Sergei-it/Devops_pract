# Zadanie 4 — Katalog projektowy dla dwóch zespołów

## 1. Cel zadania

Utworzenie katalogu `/srv/projekt` z odpowiednimi uprawnieniami dla zespołu programistów (`developers`) i testerów (`testers`).

Użytkownicy:
- `developer1`
- `developer2`
- `tester1`

## 2. Utworzenie grup i użytkowników

Utworzono grupy:

```bash
sudo groupadd -f developers
sudo groupadd -f testers
```

Utworzono użytkowników i dodano ich do odpowiednich grup:

```bash
sudo useradd -m -s /bin/bash developer1
sudo useradd -m -s /bin/bash developer2
sudo useradd -m -s /bin/bash tester1

sudo usermod -aG developers developer1
sudo usermod -aG developers developer2
sudo usermod -aG testers tester1
```

## 3. Utworzenie katalogu i konfiguracja uprawnień

Utworzono katalog i ustawiono właściciela oraz grupę:

```bash
sudo mkdir -p /srv/projekt
sudo chown root:developers /srv/projekt
sudo chmod 2770 /srv/projekt
```

Bit SGID powoduje dziedziczenie grupy `developers` przez nowe pliki i katalogi.

Ustawiono ACL dla katalogu:

```bash
sudo setfacl -m u::rwx,g::rwx,g:testers:rx,m::rwx,o::--- /srv/projekt
```

Ustawiono domyślne ACL dla nowych plików i katalogów:

```bash
sudo setfacl -d -m u::rwx,g::rwx,g:testers:rx,m::rwx,o::--- /srv/projekt
```

## 4. Weryfikacja uprawnień katalogu

Polecenie:

```bash
ls -ld /srv/projekt
```

Wynik:

```text
drwxrws---+ 2 root developers 4096 Dec 13 23:50 /srv/projekt
```

Pełny wynik `getfacl /srv/projekt`:

```text
# file: srv/projekt
# owner: root
# group: developers
# flags: -s-
user::rwx
group::rwx
group:testers:r-x
mask::rwx
other::---
default:user::rwx
default:group::rwx
default:group:testers:r-x
default:mask::rwx
default:other::---
```

## 5. Testy uprawnień

### Test 1 — utworzenie pliku przez developer2

Polecenie:

```bash
sudo -u developer2 touch /srv/projekt/test.txt
```

Wynik: polecenie zakończyło się pomyślnie.

Weryfikacja pliku:

```text
-rw-rw----+ 1 developer2 developers 22 Dec 14 00:00 /srv/projekt/test.txt
```

Plik należy do grupy `developers`, co potwierdza działanie SGID.

### Test 2 — zapis przez developer1

Polecenie:

```bash
sudo -u developer1 sh -c 'echo "Hello from developer1" >> /srv/projekt/test.txt'
```

Wynik: zapis zakończył się pomyślnie.

### Test 3 — odczyt i próba zapisu przez tester1

Odczyt:

```bash
sudo -u tester1 cat /srv/projekt/test.txt
```

Wynik:

```text
Hello from developer1
```

Próba zapisu:

```bash
sudo -u tester1 sh -c 'echo "test" >> /srv/projekt/test.txt'
```

Wynik:

```text
sh: 1: cannot create /srv/projekt/test.txt: Permission denied
```

### Test 4 — brak dostępu dla pozostałych użytkowników

Polecenie:

```bash
sudo -u nobody ls /srv/projekt
```

Wynik:

```text
ls: cannot open directory '/srv/projekt': Permission denied
```

## 6. Wnioski

Konfiguracja spełnia wymagania zadania.

- Programiści mogą tworzyć i modyfikować pliki.
- Testerzy mogą przeglądać katalog i czytać pliki, ale nie mogą ich modyfikować ani tworzyć.
- Pozostali użytkownicy nie mają dostępu do katalogu.
- Bit SGID zapewnia dziedziczenie grupy `developers`.
- Domyślne ACL zapewnia automatyczne dziedziczenie uprawnień dla nowych plików i katalogów.

Zastosowanie SGID oraz ACL umożliwia współpracę dwóch zespołów bez ręcznego ustawiania uprawnień dla każdego nowego pliku.
