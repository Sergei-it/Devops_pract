# Zadanie 7 – Śledztwo w sprawie brakującego miejsca

## 1. Cel ćwiczenia

Celem ćwiczenia było zbadanie dwóch problemów administracyjnych:

- sytuacji, w której `df` pokazuje zajęte miejsce, ale `du` nie widzi odpowiadających mu plików;
- sytuacji, w której system plików nie pozwala tworzyć nowych plików pomimo dużej ilości wolnego miejsca.

## 2. Usunięty plik, który nadal zajmuje miejsce

Utworzyłem katalog testowy i plik o rozmiarze 100 MB:

```bash
mkdir -p ~/space-lab
cd ~/space-lab
fallocate -l 100M test.log
```

Następnie uruchomiłem proces w tle, który otworzył plik:

```bash
sleep 10000 >> test.log 2>&1 &
```

PID procesu: `1097`.

### Pomiar 1 – przed usunięciem pliku

```bash
df -h .
```

Wynik: system plików miał 6.9 GB zajętego miejsca.

```bash
du -sh .
```

Wynik: `101M`.

### Pomiar 2 – po usunięciu pliku, gdy proces nadal działał

Usunąłem plik:

```bash
rm test.log
```

Następnie sprawdziłem wykorzystanie miejsca:

```bash
df -h .
```

Wynik: nadal około 6.9 GB zajętego miejsca.

```bash
du -sh .
```

Wynik: `4.0K`.

Polecenie `lsof +L1` wykazało:

- proces: `sleep`;
- PID: `1097`;
- rozmiar pliku: `104857600` bajtów;
- liczba dowiązań: `NLINK = 0`;
- deskryptory: `1w` i `2w`;
- status pliku: `(deleted)`.

### Pomiar 3 – po zakończeniu procesu

Zakończyłem proces:

```bash
kill 1097
```

Ponownie sprawdziłem:

```bash
df -h .
```

Wynik: około 6.8 GB zajętego miejsca.

```bash
du -sh .
```

Wynik: `4.0K`.

Polecenie `lsof +L1` nie zwróciło już żadnych wyników.

### Wyjaśnienie

Usunięcie pliku poleceniem `rm` usuwa jego wpis z katalogu, ale nie musi natychmiast zwalniać danych na dysku.

Jeśli proces nadal ma otwarty deskryptor pliku, system operacyjny zachowuje jego inode i bloki danych. Plik zostaje fizycznie zwolniony dopiero po zamknięciu ostatniego deskryptora i usunięciu ostatniego dowiązania.

`du` analizuje pliki dostępne przez strukturę katalogów, dlatego nie widzi usuniętego pliku. `df` pokazuje natomiast rzeczywiste wykorzystanie bloków systemu plików.

### Prawidłowa reakcja administratora

1. Zidentyfikować otwarty usunięty plik za pomocą `lsof +L1`.
2. Ustalić proces i jego PID.
3. Sprawdzić, czy można bezpiecznie zrestartować usługę lub zamknąć plik.
4. Po zamknięciu deskryptora ponownie sprawdzić `df -h`.

Nie należy bez sprawdzenia zabijać przypadkowych procesów systemowych.

## 3. Wyczerpanie inode

W celu bezpiecznego przeprowadzenia testu utworzyłem osobny system plików w pliku obrazu o rozmiarze 64 MB.

```bash
sudo fallocate -l 64M /var/tmp/inode-lab.img
sudo mkfs.ext4 -F -N 1024 /var/tmp/inode-lab.img
sudo mkdir -p /mnt/inode-lab
sudo mount -o loop /var/tmp/inode-lab.img /mnt/inode-lab
sudo chown devops:devops /mnt/inode-lab
```

System plików został utworzony z ograniczoną liczbą inode – 1024.

### Tworzenie plików

```bash
for i in $(seq 1 2000); do
  touch /mnt/inode-lab/file-$i 2>/dev/null || {
    echo "Nie można utworzyć kolejnego pliku: $i"
    break
  }
done
```

Wynik:

`Nie można utworzyć kolejnego pliku: 1014`

### Wyniki pomiarów

Polecenie `df -h /mnt/inode-lab`:

| Parametr | Wynik |
|---|---:|
| Rozmiar | 60 MB |
| Zajęte miejsce | 48 KB |
| Wolne miejsce | 56 MB |
| Użycie | 1% |

Polecenie `df -i /mnt/inode-lab`:

| Parametr | Wynik |
|---|---:|
| Liczba inode | 1024 |
| Użyte inode | 1024 |
| Wolne inode | 0 |
| Użycie inode | 100% |

### Wyjaśnienie

Inode to struktura systemu plików przechowująca metadane pliku, między innymi jego właściciela, uprawnienia, rozmiar i informacje o blokach danych.

Każdy nowy plik wymaga dostępnego inode. W tym eksperymencie wszystkie 1024 inode zostały wykorzystane, dlatego system nie pozwolił utworzyć kolejnego pliku, mimo że pozostało 56 MB wolnego miejsca.

### Prawidłowa reakcja administratora

1. Sprawdzić wykorzystanie inode poleceniem `df -i`.
2. Znaleźć katalogi zawierające bardzo dużą liczbę małych plików.
3. Usunąć niepotrzebne pliki lub zastosować odpowiednią rotację i retencję danych.
4. W razie potrzeby zaplanować system plików z większą liczbą inode.

## 4. Wnioski

Ćwiczenie wykazało dwa różne problemy:

- Usunięty plik może nadal zajmować miejsce, jeśli proces utrzymuje otwarty deskryptor.
- System plików może nie pozwalać na tworzenie nowych plików, nawet gdy ma dużo wolnego miejsca, jeśli wyczerpano inode.

Podstawowe narzędzia diagnostyczne:

| Polecenie | Zastosowanie |
|---|---|
| `df -h` | Kontrola zajętego i wolnego miejsca |
| `du -sh` | Pomiar rozmiaru katalogów |
| `df -i` | Kontrola wykorzystania inode |
| `lsof +L1` | Wyszukiwanie usuniętych, ale nadal otwartych plików |
| `find` | Wyszukiwanie plików w katalogach |

## 5. Sprzątanie środowiska testowego

Po zakończeniu testu odmontowałem system plików i usunąłem plik obrazu:

```bash
sudo umount /mnt/inode-lab
sudo rm /var/tmp/inode-lab.img
sudo rmdir /mnt/inode-lab
```

Sprawdziłem również, że punkt montowania nie jest już aktywny.

**Wynik:** środowisko testowe zostało usunięte.
