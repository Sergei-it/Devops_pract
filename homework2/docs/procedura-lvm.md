# Procedura bezpiecznej zmiany danych na woluminie LVM

## 1. Warunki wstępne

Celem procedury jest wykonanie ryzykownej zmiany danych na woluminie LVM oraz sprawdzenie możliwości przywrócenia poprzedniego stanu za pomocą migawki (snapshot).

Laboratorium zostało wykonane w Ubuntu Server 24.04.5 LTS.

Wykorzystane narzędzia:
- LVM2
- losetup
- ext4
- util-linux

Wymagania:
- uprawnienia administratora (`sudo`);
- zainstalowany pakiet `lvm2`;
- dostępne miejsce na dysku do utworzenia pliku wirtualnego;
- wolumin źródłowy i migawka muszą znajdować się w tej samej grupie VG.

**Ważne:** rozmiar migawki należy dobrać do przewidywanej ilości zmienianych bloków w czasie jej istnienia. Nie należy dopuszczać do osiągnięcia `Data% = 100%`, ponieważ klasyczna migawka LVM może wtedy stać się nieaktywna i nie będzie można użyć jej do wycofania zmiany.

Migawka nie zastępuje niezależnej kopii zapasowej. Jeżeli uszkodzeniu ulegnie fizyczne urządzenie zawierające zarówno wolumin źródłowy, jak i migawkę, można utracić oba.

## 2. Przygotowanie – utworzenie laboratorium i migawki

### 2.1. Utworzenie wirtualnego dysku

Utworzenie katalogu i pliku o rozmiarze 2 GB:

```bash
sudo mkdir -p /var/lib/lvm-lab
sudo fallocate -l 2G /var/lib/lvm-lab/disk.img
ls -lh /var/lib/lvm-lab/disk.img
```

### 2.2. Podłączenie pliku jako urządzenia loop

```bash
sudo losetup --find --show /var/lib/lvm-lab/disk.img
```

W laboratorium otrzymano urządzenie:

```text
/dev/loop0
```

Sprawdzenie:

```bash
sudo losetup -l /dev/loop0
```

Wynik potwierdził powiązanie z plikiem `/var/lib/lvm-lab/disk.img`.

### 2.3. Utworzenie Physical Volume i Volume Group

```bash
sudo pvcreate /dev/loop0
sudo vgcreate vg_lab /dev/loop0
```

Wynik:

```text
Physical volume "/dev/loop0" successfully created.
Volume group "vg_lab" successfully created
```

Kontrola:

```bash
sudo pvs
sudo vgs
```

Utworzono grupę `vg_lab` o wielkości około 2 GB.

### 2.4. Utworzenie Logical Volume

```bash
sudo lvcreate -L 1G -n lv_data vg_lab
```

Wynik:

```text
Logical volume "lv_data" created.
```

### 2.5. Utworzenie systemu plików i montowanie

```bash
sudo mkfs.ext4 /dev/vg_lab/lv_data
sudo mkdir -p /mnt/lvm-lab
sudo mount /dev/vg_lab/lv_data /mnt/lvm-lab
```

Kontrola:

```bash
df -hT /mnt/lvm-lab
```

Wynik:

```text
Filesystem                 Type  Size  Used Avail Use% Mounted on
/dev/mapper/vg_lab-lv_data ext4  974M   24K  907M   1% /mnt/lvm-lab
```

### 2.6. Utworzenie danych początkowych

```bash
sudo mkdir -p /mnt/lvm-lab/data
echo "ORIGINAL DATA - version 1" | sudo tee /mnt/lvm-lab/data/important.txt
sync
```

Kontrola:

```bash
cat /mnt/lvm-lab/data/important.txt
```

Wynik:

```text
ORIGINAL DATA - version 1
```

### 2.7. Utworzenie migawki

```bash
sudo lvcreate -L 500M -s -n lv_data_snap /dev/vg_lab/lv_data
```

Wynik:

```text
Logical volume "lv_data_snap" created.
```

Kontrola:

```bash
sudo lvs -a -o lv_name,vg_name,lv_size,origin,data_percent,lv_attr
```

Wynik:

```text
LV           VG        LSize   Origin  Data%  Attr
lv_data      vg_lab      1.00g                owi-aos---
lv_data_snap vg_lab    500.00m lv_data 0.01   swi-a-s---
```

Migawka została utworzona poprawnie. Wartość `Data%` wynosiła 0.01%.

## 3. Kroki zmiany danych

Przed wykonaniem zmiany należy upewnić się, że migawka istnieje i jest aktywna.

Sprawdzenie:

```bash
sudo lvs -a vg_lab
```

Następnie wykonano symulację ryzykownej zmiany danych:

```bash
echo "CORRUPTED DATA - version 2" | sudo tee /mnt/lvm-lab/data/important.txt
```

Wynik:

```text
CORRUPTED DATA - version 2
```

Sprawdzenie aktualnej zawartości:

```bash
cat /mnt/lvm-lab/data/important.txt
```

Wynik:

```text
CORRUPTED DATA - version 2
```

Migawka zachowała możliwość odtworzenia poprzedniej wersji danych.

Kontrola wykorzystania migawki:

```bash
sudo lvs -o lv_name,lv_size,origin,data_percent vg_lab
```

Wynik:

```text
LV           LSize   Origin  Data%
lv_data        1.00g
lv_data_snap 500.00m lv_data 0.01
```

## 4. Weryfikacja

Przed wycofaniem zmiany sprawdzono, czy:
- plik zawiera zmienione dane;
- migawka nadal istnieje;
- migawka nie jest zapełniona.

Następnie wykonano synchronizację danych i odmontowanie systemu plików:

```bash
sync
sudo umount /mnt/lvm-lab
```

Kontrola:

```bash
findmnt /mnt/lvm-lab
```

Polecenie nie zwróciło wyniku, co potwierdziło odmontowanie systemu plików.

## 5. Wycofanie zmiany (rollback)

Wycofanie wykonano za pomocą polecenia:

```bash
sudo lvconvert --merge /dev/vg_lab/lv_data_snap
```

Wynik:

```text
Merging of volume vg_lab/lv_data_snap started.
vg_lab/lv_data: Merged: 100.00%
```

Migawka została połączona z woluminem źródłowym, a pierwotne dane zostały przywrócone.

Ponownie zamontowano wolumin:

```bash
sudo mount /dev/vg_lab/lv_data /mnt/lvm-lab
```

Sprawdzenie danych:

```bash
cat /mnt/lvm-lab/data/important.txt
```

Wynik:

```text
ORIGINAL DATA - version 1
```

Sprawdzenie systemu plików:

```bash
df -hT /mnt/lvm-lab
```

Wynik:

```text
Filesystem                 Type  Size  Used Avail Use% Mounted on
/dev/mapper/vg_lab-lv_data ext4  974M   32K  907M   1% /mnt/lvm-lab
```

Kontrola LVM po wycofaniu:

```bash
sudo vgs
sudo lvs -o lv_name,lv_size,origin,data_percent vg_lab
```

Wynik potwierdził, że migawka została usunięta po scaleniu, a w grupie `vg_lab` pozostało około 1020 MB wolnego miejsca.

**Interpretacja:** procedura rollback zakończyła się sukcesem. Dane zostały przywrócone do stanu sprzed ryzykownej zmiany.

## 6. Sprzątanie

Po zakończeniu eksperymentu usunięto zasoby laboratoryjne w odwrotnej kolejności ich tworzenia.

Odmontowanie systemu plików:

```bash
sudo umount /mnt/lvm-lab
```

Usunięcie Logical Volume:

```bash
sudo lvremove /dev/vg_lab/lv_data
```

Usunięcie Volume Group:

```bash
sudo vgremove vg_lab
```

Usunięcie Physical Volume:

```bash
sudo pvremove /dev/loop0
```

Odłączenie urządzenia loop:

```bash
sudo losetup -d /dev/loop0
```

Usunięcie pliku wirtualnego dysku:

```bash
sudo rm /var/lib/lvm-lab/disk.img
sudo rmdir /var/lib/lvm-lab
```

Kontrola końcowa:

```bash
sudo pvs
