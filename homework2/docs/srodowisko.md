
# Zadanie 1 — Środowisko do ćwiczeń

## 1. Wybrana metoda instalacji

Ubuntu Server 24.04 LTS uruchomiony jako maszyna wirtualna

u@devops:~$ lsb_release -a
No LSB modules are available.
Distributor ID: Ubuntu
Description:    Ubuntu 24.04.5 LTS
Release:        24.04
Codename:       noble

z wykorzystaniem QEMU/KVM i libvirt na systemie Debian.

Dostęp do maszyny wirtualnej odbywa się przez SSH.

## 2. Aktualizacja systemu

u@devops:~$ sudo apt update
[sudo] password for devops: 
Hit:1 http://nl.archive.ubuntu.com/ubuntu noble InRelease
Hit:2 http://nl.archive.ubuntu.com/ubuntu noble-updates InRelease             
Hit:3 http://nl.archive.ubuntu.com/ubuntu noble-backports InRelease           
Hit:4 http://security.ubuntu.com/ubuntu noble-security InRelease
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
All packages are up to date.

Aktualizacja zakończyła się bez błędów.

## 3. Zainstalowane narzędzia

Narzędzia z lekcji 1:

- git
- curl
- wget
- unzip
- htop
- tree
- jq

Dodatkowe pakiety:

- strace
- acl
- sysstat
- lvm2

## 5. Weryfikacja

Wszystkie wymagane polecenia są dostępne:

- `strace` — /usr/bin/strace
- `setfacl` — /usr/bin/setfacl
- `iostat` — /usr/bin/iostat
- `pvs` — /usr/sbin/pvs

Polecenie `sudo apt update` zakończyło się bez błędów.

## 6. Migawka maszyny wirtualnej

Utworzono migawkę czystego stanu systemu:

`ubuntu-24.04-clean-devops`

Data utworzenia: 2026-12-13.

## 7. Napotkane problemy

Podczas przygotowania środowiska nie napotkano problemów
uniemożliwiających wykonanie zadania.
