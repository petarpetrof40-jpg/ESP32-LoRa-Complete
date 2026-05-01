# RF / SubGHz Команды — Bruce Firmware
# RF / SubGHz Commands — Bruce Firmware

Полная документация по RF командам для M5Stack CARDPUTER ADV с прошивкой Bruce.  
Full documentation of RF commands for M5Stack CARDPUTER ADV with Bruce firmware.

---

## Содержание / Table of Contents

- [Прослушивание / Listening](#прослушивание--listening)
- [Передача / Transmission](#передача--transmission)
- [Работа с файлами / File Operations](#работа-с-файлами--file-operations)
- [Параметры команд / Command Parameters](#параметры-команд--command-parameters)
- [Примеры / Examples](#примеры--examples)
- [Коды ошибок / Error Codes](#коды-ошибок--error-codes)

---

## Прослушивание / Listening

### `subghz rx <timeout_ms>`

Прослушивание RF сигналов в стандартном режиме.  
Listen for RF signals in standard mode.

| Параметр | Тип | Описание |
|---|---|---|
| `timeout_ms` | int | Время прослушивания в миллисекундах |

**Примеры / Examples:**
```
subghz rx 5000     # Слушать 5 секунд / Listen 5 seconds
subghz rx 10000    # Слушать 10 секунд / Listen 10 seconds
subghz rx 30000    # Слушать 30 секунд / Listen 30 seconds
```

**PowerShell:**
```powershell
$port.WriteLine("subghz rx 5000")
Start-Sleep -Milliseconds 5500
Write-Host $port.ReadExisting()
```

---

### `subghz rx raw <timeout_ms>`

Прослушивание в RAW режиме — захват необработанного сигнала.  
Listen in RAW mode — capture raw signal data.

```
subghz rx raw 5000     # RAW захват 5 секунд / RAW capture 5 seconds
```

---

## Передача / Transmission

### `subghz tx <data> <frequency_hz> <te_us> <count>`

Отправить RF сигнал с заданными параметрами.  
Send RF signal with specified parameters.

| Параметр | Тип | Описание |
|---|---|---|
| `data` | hex | Данные для отправки (hex, напр. 0xFFFFFFFF) |
| `frequency_hz` | int | Частота в Гц (напр. 433920000) |
| `te_us` | int | Длительность элемента в мкс (напр. 512) |
| `count` | int | Количество повторений (напр. 50) |

**Примеры по частотам / Frequency examples:**

```bash
# 315 МГц (США, гаражные ворота) / 315 MHz (US, garage doors)
subghz tx 0xFFFFFFFF 315000000 512 50

# 433.92 МГц (стандарт Европа/Азия) / 433.92 MHz (Europe/Asia standard)
subghz tx 0xFFFFFFFF 433920000 512 50

# 433 МГц CC1101
subghz tx 0xABCD1234 433000000 512 100

# 868 МГц (Европа IoT) / 868 MHz (Europe IoT)
subghz tx 0xDEADBEEF 868000000 512 50

# 915 МГц (США IoT) / 915 MHz (US IoT)
subghz tx 0xDEADBEEF 915000000 512 50

# 2.4 ГГц (NRF24L01) / 2.4 GHz (NRF24L01)
subghz tx 0xDEADBEEF 2400000000 512 50
```

---

### `subghz tx_from_file <path>`

Отправить RF сигнал из сохранённого файла .sub.  
Send RF signal from a saved .sub file.

```bash
subghz tx_from_file /ext/subghz/garage.sub
subghz tx_from_file /ext/subghz/doorbell.sub
subghz tx_from_file /ext/subghz/signal.sub
```

---

## Работа с файлами / File Operations

### Структура .sub файла / .sub File Structure

Файлы .sub — это текстовые файлы формата Flipper Zero SubGHz.  
The .sub files are Flipper Zero SubGHz text format files.

```
Filetype: Flipper SubGhz RAW File
Version: 1
Frequency: 433920000
Preset: FuriHalSubGhzPresetOok650Async
Protocol: RAW
RAW_Data: 10000 -10000 10000 -10000
```

---

## Параметры команд / Command Parameters

### Частоты / Frequencies

| Частота / Frequency | Регион / Region | Применение / Use Case |
|---|---|---|
| 315 MHz | США / USA | Гаражные ворота, автомобили / Garage doors, cars |
| 433.92 MHz | Европа, Азия / Europe, Asia | Брелоки, датчики / Key fobs, sensors |
| 868 MHz | Европа / Europe | LoRa, умный дом / LoRa, smart home |
| 915 MHz | США / USA | LoRa, умный дом / LoRa, smart home |
| 2400 MHz | Весь мир / Global | NRF24L01, WiFi, Bluetooth |

### TE (Time Element) значения / TE Values

| TE (мкс) | Протокол |
|---|---|
| 256 | Princeton, NEC (быстрый) |
| 512 | Princeton (стандартный) |
| 650 | OOK650 (Flipper стандарт) |
| 1000 | Медленные протоколы |

---

## Примеры / Examples

### Захват и повтор сигнала / Capture and Replay

```powershell
# Шаг 1: Прослушать сигнал / Step 1: Listen for signal
$port.WriteLine("subghz rx 5000")
Start-Sleep -Milliseconds 5500
$captured = $port.ReadExisting()
Write-Host "Захвачено / Captured: $captured"

# Шаг 2: Повторить из файла / Step 2: Replay from file
$port.WriteLine("subghz tx_from_file /ext/subghz/captured.sub")
Start-Sleep -Milliseconds 2000
```

### Перебор частот / Frequency Scan

```powershell
$frequencies = @(315000000, 433920000, 868000000, 915000000)
foreach ($freq in $frequencies) {
    Write-Host "Слушаю / Listening $freq Hz..."
    $port.WriteLine("subghz rx 2000")
    Start-Sleep -Milliseconds 2500
    $response = $port.ReadExisting()
    if ($response) {
        Write-Host "Найдено / Found: $response"
    }
}
```

---

## Коды ошибок / Error Codes

| Ошибка / Error | Описание |
|---|---|
| `No module` | RF модуль не обнаружен / RF module not found |
| `Busy` | Канал занят / Channel busy |
| `Timeout` | Время ожидания истекло / Timeout expired |
| `File not found` | Файл .sub не найден / .sub file not found |
