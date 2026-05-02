# Гайд подключения RF модулей
# RF Module Connection Guide

Схемы и инструкции по подключению CC1101, LoRa SX127x и NRF24L01 к M5Stack CARDPUTER ADV.  
Wiring diagrams and instructions for connecting CC1101, LoRa SX127x, and NRF24L01 to M5Stack CARDPUTER ADV.

---

## Содержание / Table of Contents

- [CC1101](#cc1101)
- [LoRa SX1276/SX1278](#lora-sx1276sx1278)
- [NRF24L01](#nrf24l01)
- [Питание / Power Supply](#питание--power-supply)
- [Устранение неисправностей / Troubleshooting](#устранение-неисправностей--troubleshooting)

---

## CC1101

### Характеристики / Specifications

| Параметр | Значение |
|---|---|
| Интерфейс | SPI |
| Питание | 1.8V – 3.6V (обычно 3.3V) |
| Частоты | 300–928 MHz |
| Мощность | до +10 dBm |
| Дальность | до 500 м на открытом воздухе |

### Подключение / Wiring

```
CC1101          M5Stack CARDPUTER ADV
-------         -------------------
VCC  ───────── 3.3V
GND  ───────── GND
SCK  ───────── GPIO 12 (SPI CLK)
MOSI ───────── GPIO 11 (SPI MOSI)
MISO ───────── GPIO 13 (SPI MISO)
CSN  ───────── GPIO 10 (SPI CS)
GDO0 ───────── GPIO 20 (необязательно / optional)
GDO2 ───────── GPIO 4  (необязательно / optional)
```

### Проверка подключения / Connection Test

```powershell
# Сканировать SPI устройства / Scan SPI devices
$port.WriteLine("i2c scan")    # Косвенная проверка / Indirect check
Start-Sleep -Milliseconds 1000

# Тест RF на 433 МГц / RF test at 433 MHz
$port.WriteLine("subghz rx 3000")
Start-Sleep -Milliseconds 3500
Write-Host $port.ReadExisting()
```

---

## LoRa SX1276/SX1278

### Характеристики / Specifications

| Параметр | Значение |
|---|---|
| Интерфейс | SPI |
| Питание | 1.8V – 3.7V (обычно 3.3V) |
| SX1276: частоты | 137–1020 MHz |
| SX1278: частоты | 137–525 MHz |
| Мощность | до +20 dBm |
| Дальность | до 15 км в открытом поле |
| Чувствительность | -148 dBm |

### Подключение / Wiring

```
LoRa SX127x     M5Stack CARDPUTER ADV
-----------     -------------------
VCC  ───────── 3.3V
GND  ───────── GND
SCK  ───────── GPIO 12 (SPI CLK)
MOSI ───────── GPIO 11 (SPI MOSI)
MISO ───────── GPIO 13 (SPI MISO)
NSS  ───────── GPIO 10 (SPI CS)
RST  ───────── GPIO 20 (сброс / reset)
DIO0 ───────── GPIO 4  (прерывание / interrupt)
DIO1 ───────── не требуется / not required
DIO2 ───────── не требуется / not required
```

### Частоты / Frequencies

| Модуль | Частота |
|---|---|
| SX1276 EU | 868 MHz |
| SX1276 US | 915 MHz |
| SX1278 | 433 MHz |

### Тест LoRa / LoRa Test

```powershell
# Прослушать LoRa 868 МГц / Listen LoRa 868 MHz
$port.WriteLine("subghz rx 5000")
Start-Sleep -Milliseconds 5500
Write-Host $port.ReadExisting()

# Отправить тест на 868 МГц / Send test at 868 MHz
$port.WriteLine("subghz tx 0xDEADBEEF 868000000 512 10")
Start-Sleep -Milliseconds 2000
Write-Host $port.ReadExisting()
```

---

## NRF24L01

### Характеристики / Specifications

| Параметр | Значение |
|---|---|
| Интерфейс | SPI |
| Питание | **1.9V – 3.6V** (строго 3.3V!) |
| Частота | 2.4 GHz (2400–2525 MHz) |
| Каналы | 126 |
| Скорость | 250kbps / 1Mbps / 2Mbps |
| Мощность | -18 / -12 / -6 / 0 dBm |
| Дальность | до 100 м (стандарт) / до 1100 м (PA+LNA версия) |

### ⚠️ ВАЖНО — Питание NRF24L01 / IMPORTANT — NRF24L01 Power

NRF24L01 очень чувствителен к питанию! Добавьте конденсатор:

```
3.3V ──┬── NRF24L01 VCC
       │
      [100µF] + [10nF] (параллельно / in parallel)
       │
GND  ──┴── NRF24L01 GND
```

### Подключение / Wiring

```
NRF24L01        M5Stack CARDPUTER ADV
--------        -------------------
VCC  ───────── 3.3V (с конденсатором! / with capacitor!)
GND  ───────── GND
SCK  ───────── GPIO 12 (SPI CLK)
MOSI ───────── GPIO 11 (SPI MOSI)
MISO ───────── GPIO 13 (SPI MISO)
CSN  ───────── GPIO 10 (SPI CS)
CE   ───────── GPIO 20 (Chip Enable)
IRQ  ───────── GPIO 4  (необязательно / optional)
```

### Тест NRF24L01 / NRF24L01 Test

```powershell
# Сканировать 2.4 ГГц диапазон / Scan 2.4 GHz band
$port.WriteLine("subghz rx 3000")
Start-Sleep -Milliseconds 3500
Write-Host $port.ReadExisting()

# Проверить I2C (дополнительная проверка)
$port.WriteLine("i2c scan")
Start-Sleep -Milliseconds 1500
Write-Host $port.ReadExisting()
```

---

## Питание / Power Supply

### Рекомендации / Recommendations

| Модуль | Напряжение | Ток (RX) | Ток (TX) |
|---|---|---|---|
| CC1101 | 3.3V | 15.6 mA | 29.4–37.5 mA |
| LoRa SX1278 | 3.3V | 10.3 mA | 120 mA (+20dBm) |
| NRF24L01 | 3.3V | 11–14 mA | 11.3 mA (0dBm) |

### Схема питания / Power Scheme

```
M5Stack CARDPUTER ADV
   3.3V ──┬──────────── CC1101 VCC
          ├──────────── LoRa SX127x VCC
          └── [100µF] ─ NRF24L01 VCC

   GND  ──┴──────────── Все модули GND / All modules GND
```

---

## Устранение неисправностей / Troubleshooting

| Симптом | Причина | Решение |
|---|---|---|
| Нет ответа от модуля | Неправильное подключение | Проверьте MOSI/MISO/SCK/CS |
| Ошибка SPI | Конфликт на шине | Используйте разные CS пины |
| NRF24L01 зависает | Недостаточное питание | Добавьте 100µF конденсатор |
| Нет RF приёма | Антенна не подключена | Подключите антенну |
| LoRa не инициализируется | Неверный NSS пин | Проверьте GPIO 10 |
| Плохой сигнал | Интерференция | Отдалите устройства друг от друга |

---

## Антенны / Antennas

### Рекомендуемые антенны / Recommended Antennas

| Модуль | Тип антенны | Примечание |
|---|---|---|
| CC1101 (433 МГц) | Спиральная 433 МГц | 17 см проволока = λ/4 |
| LoRa (868 МГц) | LoRa 868 МГц | 8.6 см проволока = λ/4 |
| NRF24L01 | Встроенная / внешняя | Версия PA+LNA лучше |

### Расчёт длины антенны (λ/4) / Antenna Length Calculation

```
Длина (мм) = 75000 / Частота (МГц)

315 MHz → 238 мм (23.8 см)
433 MHz → 173 мм (17.3 см)
868 MHz →  86 мм ( 8.6 см)
915 MHz →  82 мм ( 8.2 см)
```
