
# FHS – notatki

## 1. Katalogi systemu Linux

### /etc
Zawiera globalne pliki konfiguracyjne systemu i usług.
Sięgam do tego katalogu, gdy muszę zmienić konfigurację systemu lub aplikacji.

### /var/log
Zawiera pliki dzienników systemowych i aplikacji.
Korzystam z niego podczas diagnozowania błędów i analizowania działania usług.

### /usr/bin
Zawiera pliki wykonywalne programów i narzędzi systemowych.
Korzystam z tego katalogu, gdy uruchamiam polecenia i programy.

### /opt
Przeznaczony jest na dodatkowe oprogramowanie instalowane poza standardową strukturą systemu.
Korzystam z niego podczas instalowania i zarządzania dodatkowymi aplikacjami.

### /tmp
Zawiera pliki tymczasowe tworzone przez system i aplikacje.
Korzystam z niego podczas testowania, uruchamiania skryptów i przechowywania danych tymczasowych.

### /boot
Zawiera pliki potrzebne do uruchomienia systemu, między innymi jądro Linux i initramfs.
Korzystam z niego podczas diagnozowania problemów z uruchamianiem systemu i konfiguracją bootloadera.

## 2. Globalna konfiguracja Git

Ścieżka do globalnego pliku konfiguracyjnego Git:

file:/home/snei/.gitconfig 

Plik zawiera ustawienia użytkownika, takie jak nazwa i adres e-mail.
Znajduje się w katalogu domowym użytkownika, ponieważ konfiguracja globalna dotyczy konkretnego użytkownika, a nie całego systemu.

## 3. Rozmiary katalogów

| Katalog 	| Rozmiar |
|---|---|
| /var/log 	| 162M |
| /var/cache 	| 127M |
| /var/lib 	| 1.7G |

## 4. Podsumowanie

Znajomość struktury FHS ułatwia zarządzanie systemem Linux, diagnozowanie problemów, analizowanie logów oraz konfigurację usług.
