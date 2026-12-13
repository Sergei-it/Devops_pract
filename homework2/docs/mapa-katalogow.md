# Zadanie 2 — Mapa katalogów usługi

 Wybrana usługa: APT

## 1. Konfiguracja — `/etc/apt`

ls -ld /etc/apt
drwxr-xr-x 9 root root 4096 Dec 13 19:14 /etc/apt

Katalog zawiera pliki konfiguracyjne APT, w tym ustawienia repozytoriów i źródeł pakietów.

## 2. Dane — `/var/lib/apt/lists`

Katalog zawiera lokalne listy pakietów i metadane pobierane z repozytoriów Ubuntu.

Weryfikacja:
ls -ld /var/lib/apt/lists
drwxr-xr-x 4 root root 12288 Dec 13 19:20 /var/lib/apt/lists

## 3. Logi — `/var/log/apt/history.log`

Plik przechowuje historię operacji wykonywanych przez APT, takich jak instalowanie, aktualizowanie i usuwanie pakietów.

Weryfikacja:

ls -l /var/log/apt/history.log
-rw-r--r-- 1 root root 85708 Dec 13 21:54 /var/log/apt/history.log

## 4. Program wykonywalny — `/usr/bin/apt`

Jest to plik wykonywalny programu APT, który umożliwia zarządzanie pakietami z poziomu terminala.

Weryfikacja:

ls -l /usr/bin/apt
-rwxr-xr-x 1 root root 18824 Nov  2 12:55 /usr/bin/apt

Dodatkowa weryfikacja:

command -v apt
/usr/bin/apt

## Zachowanie ścieżek podczas odinstalowania pakietu

- `/etc/apt` — podczas `apt remove` pliki konfiguracyjne pakietu są zazwyczaj zachowywane; `apt purge` usuwa pliki konfiguracyjne należące do pakietu.
- `/var/lib/apt/lists` — listy pakietów są danymi używanymi przez APT; mogą pozostać po odinstalowaniu pakietu i nie muszą być automatycznie usuwane.
- `/var/log/apt/history.log` — historia operacji jest przechowywana w dzienniku; może pozostać po odinstalowaniu pakietu.
- `/usr/bin/apt` — plik wykonywalny zostanie usunięty razem z pakietem `apt`.


