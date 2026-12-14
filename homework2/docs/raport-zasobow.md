# Raport o stanie maszyny

## 1. Obciążenie procesora (CPU)

**Dane:**
- Liczba dostępnych rdzeni: 4
- Load average:
  - 1 minuta: 0.00
  - 5 minut: 0.00
  - 15 minut: 0.00

**Interpretacja:**

System ma 4 dostępne rdzenie procesora. Średnie obciążenie wynosi 0.00 dla wszystkich trzech przedziałów czasowych. Jest to zdrowy wynik, ponieważ obciążenie jest znacznie niższe niż liczba dostępnych rdzeni.

## 2. Wykorzystanie pamięci RAM

**Dane:**

| Parametr | Wartość |
|---|---:|
| Całkowita pamięć RAM | 7.8 GiB |
| Używana pamięć | 432 MiB |
| Wolna pamięć (free) | 7.0 GiB |
| Bufory i cache | 580 MiB |
| Dostępna pamięć (available) | 7.3 GiB |
| Całkowity swap | 4.0 GiB |
| Używany swap | 0 B |

**Wyjaśnienie free i available:**

Wartość `free` oznacza pamięć całkowicie niewykorzystaną w danym momencie. Wartość `available` określa szacowaną ilość pamięci, którą system może udostępnić aplikacjom bez konieczności korzystania ze swap.

Niska wartość `free` nie musi oznaczać problemu, ponieważ Linux wykorzystuje wolną pamięć do buforowania danych i cache. W razie potrzeby część tej pamięci może zostać zwolniona.

**Interpretacja:**

Stan pamięci jest prawidłowy. Dostępne jest 7.3 GiB RAM, a swap nie jest używany, co wskazuje na brak presji pamięciowej.

## 3. Zajętość systemów plików i wykorzystanie i-węzłów (inode)

**Dane – przestrzeń dyskowa:**

| System plików | Typ | Rozmiar | Używane | Dostępne | Użycie |
|---|---|---:|---:|---:|---:|
| /dev/mapper/ubuntu--vg-ubuntu--lv | ext4 | 24G | 6.8G | 16G | 31% |
| /dev/vda2 (/boot) | ext4 | 2.0G | 104M | 1.7G | 6% |

**Dane – i-węzły (inode):**

| System plików | Liczba inode | Używane | Użycie |
|---|---:|---:|---:|
| / | 1.5M | 111K | 8% |
| /boot | 128K | 317 | 1% |

Inode przechowują metadane plików i katalogów. Ich wyczerpanie może uniemożliwić tworzenie nowych plików nawet wtedy, gdy na dysku pozostaje wolne miejsce.

**Interpretacja:**

Wykorzystanie głównego systemu plików wynosi 31%, a wykorzystanie inode 8%. Są to bezpieczne wartości, ponieważ dostępna jest wystarczająca ilość miejsca i wolnych i-węzłów.

## 4. Pięć procesów zużywających najwięcej pamięci

**Dane:**

| Proces | PID | RSS (KiB) | %MEM |
|---|---:|---:|---:|
| multipathd | 433 | 27296 | 0.3% |
| unattended-upgrade-shutdown | 786 | 23104 | 0.2% |
| systemd-journald | 375 | 17652 | 0.2% |
| udisksd | 768 | 13608 | 0.1% |
| systemd (init) | 1 | 13264 | 0.1% |

RSS oznacza ilość pamięci fizycznej używanej przez proces, a %MEM pokazuje procent całkowitej pamięci RAM zajmowany przez dany proces.

**Interpretacja:**

Żaden z pięciu procesów nie zużywa dużej ilości pamięci. Największe wykorzystanie wynosi zaledwie 0.3% całkowitej pamięci RAM, dlatego nie widać problemu z nadmiernym zużyciem pamięci przez pojedyncze procesy.

## 5. Statystyka pamięci wirtualnej i procesora – vmstat

**Dane:**

Wykonano polecenie `vmstat 1 5`, które zebrało pięć pomiarów w odstępach jednej sekundy.

W kolejnych pomiarach zaobserwowano:
- `r`: 0 – brak procesów oczekujących na CPU.
- `b`: 0 – brak procesów w stanie nieprzerywalnego oczekiwania.
- `swpd`: 0 – swap nie jest używany.
- `si` i `so`: 0 – brak odczytu i zapisu danych do swap.
- `id`: 100% – procesor pozostawał bezczynny.
- `wa`: 0% – brak oczekiwania procesora na operacje wejścia/wyjścia.

**Interpretacja:**

Wyniki wskazują na bardzo małe obciążenie systemu. Nie występuje intensywne korzystanie ze swap ani oczekiwanie procesów na dostęp do procesora lub operacje dyskowe. Pierwszy wiersz wyników `vmstat` przedstawia średnie wartości od uruchomienia systemu, dlatego do oceny bieżącej sytuacji wykorzystano kolejne pomiary.

## 6. Statystyka operacji dyskowych – iostat

**Dane:**

Wykonano polecenie `iostat -xz 1 2`.

W pierwszym zestawieniu:
- CPU: 99.93% idle.
- Urządzenie `vda`:
  - odczyt: 0.84 operacji/s,
  - zapis: 0.51 operacji/s,
  - średnie opóźnienie odczytu: 0.14 ms,
  - średnie opóźnienie zapisu: 1.37 ms,
  - wykorzystanie urządzenia: 0.05%.
- Urządzenie `dm-0`:
  - średnie opóźnienie odczytu: 0.17 ms,
  - średnie opóźnienie zapisu: 0.97 ms,
  - wykorzystanie urządzenia: 0.21%.

W drugim pomiarze nie pojawiły się aktywne urządzenia, ponieważ parametr `-z` ukrywa urządzenia bez aktywności.

**Interpretacja:**

Podsystem dyskowy działa prawidłowo. Opóźnienia operacji odczytu i zapisu są bardzo małe, a wykorzystanie urządzeń jest bliskie zeru. Nie ma oznak przeciążenia dysku.

---

## Podsumowanie

Na podstawie zebranych danych można stwierdzić, że maszyna Ubuntu Server działa prawidłowo i nie wykazuje oznak przeciążenia. Obciążenie procesora jest bardzo niskie, pamięć RAM i swap mają duży zapas, systemy plików nie są zapełnione, a operacje dyskowe nie wykazują wysokich opóźnień.
