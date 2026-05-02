# ESP32-LoRa-CC1101-NRF24L01

> **M5Stack CARDPUTER ADV** — управление RF модулями (LoRa, CC1101, NRF24L01) через PowerShell  
> **M5Stack CARDPUTER ADV** — RF module control (LoRa, CC1101, NRF24L01) via PowerShell

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Platform: ESP32](https://img.shields.io/badge/Platform-ESP32-blue.svg)](https://www.espressif.com/)
[![Firmware: Bruce](https://img.shields.io/badge/Firmware-Bruce-green.svg)](https://github.com/pr3y/Bruce)

---

## 📋 Содержание / Table of Contents

- [Описание / Description](#описание--description)
- [Поддерживаемые модули / Supported Modules](#поддерживаемые-модули--supported-modules)
- [Быстрый старт / Quick Start](#быстрый-старт--quick-start)
- [Структура репозитория / Repository Structure](#структура-репозитория--repository-structure)
- [Скрипты / Scripts](#скрипты--scripts)
- [Документация / Documentation](#документация--documentation)
- [Примеры / Examples](#примеры--examples)
- [Требования / Requirements](#требования--requirements)
- [Установка / Installation](#установка--installation)

---

## Описание / Description

**RU:** Этот репозиторий содержит PowerShell скрипты и документацию для управления RF модулями на **M5Stack CARDPUTER ADV** с прошивкой **Bruce**. Поддерживаются модули LoRa, CC1101 и NRF24L01.

**EN:** This repository contains PowerShell scripts and documentation for controlling RF modules on the **M5Stack CARDPUTER ADV** running **Bruce** firmware. LoRa, CC1101, and NRF24L01 modules are supported.

**Устройство / Device:**
- M5Stack CARDPUTER ADV (ESP32-S3)
- Прошивка / Firmware: Bruce (penetration testing)
- Подключение / Connection: COM20, 115200 baud

---

## Поддерживаемые модули / Supported Modules

| Модуль / Module | Интерфейс / Interface | Частоты / Frequencies |
|---|---|---|
| **LoRa (SX1276/SX1278)** | SPI | 433 / 868 / 915 MHz |
| **CC1101** | SPI | 300–928 MHz |
| **NRF24L01** | SPI | 2.4 GHz |

---

## Быстрый старт / Quick Start

```powershell
# Подключиться к M5Stack CARDPUTER ADV / Connect to M5Stack CARDPUTER ADV
$port = New-Object System.IO.Ports.SerialPort("COM20", 115200)
$port.Encoding = [System.Text.Encoding]::ASCII
$port.Open()

# Прослушивать RF сигналы на 433 МГц (5 секунд)
# Listen for RF signals at 433 MHz (5 seconds)
$port.WriteLine("subghz rx 5000")
Start-Sleep -Milliseconds 5500
Write-Host $port.ReadExisting()

# Закрыть соединение / Close connection
$port.Close()
$port.Dispose()
```

---

## Структура репозитория / Repository Structure

```
ESP32-LoRa-CC1101-NRF24L01/
├── README.md               # Этот файл / This file
├── LICENSE                 # MIT License
├── .gitignore              # Git exclusions
├── CONTRIBUTING.md         # Contribution guide / Гайд для контрибьютеров
├── scripts/
│   ├── M5Stack-RF-Commands.ps1   # Все RF команды / All RF commands
│   ├── RF-Listener.ps1           # Прослушивание RF / RF listening
│   ├── RF-Transmitter.ps1        # Отправка RF / RF transmission
│   ├── I2C-Scanner.ps1           # Сканирование I2C / I2C scanning
│   └── GPIO-Control.ps1          # Управление GPIO / GPIO control
├── docs/
│   ├── RF-Commands.md            # Документация RF команд / RF commands docs
│   ├── GPIO-Pins.md              # Описание GPIO пинов / GPIO pin descriptions
│   ├── I2C-Devices.md            # I2C устройства и адреса / I2C devices & addresses
│   ├── Frequencies.md            # RF частоты / RF frequencies
│   └── Connection-Guide.md       # Гайд подключения / Connection guide
└── examples/
    ├── Listen-433MHz.ps1         # Пример прослушивания 433 МГц
    ├── Send-RF-Signal.ps1        # Пример отправки RF сигнала
    ├── Scan-I2C.ps1              # Пример сканирования I2C
    └── GPIO-LED-Control.ps1      # Пример управления GPIO светодиодом
```

---

## Скрипты / Scripts

### `scripts/M5Stack-RF-Commands.ps1`
Главный скрипт со всеми RF командами. Включает функции для прослушивания, отправки сигналов, сканирования I2C и управления GPIO.

### `scripts/RF-Listener.ps1`
Скрипт для прослушивания RF сигналов на разных частотах (433/868/915 МГц, RAW режим).

### `scripts/RF-Transmitter.ps1`
Скрипт для отправки RF сигналов с настраиваемой частотой, данными и количеством повторений.

### `scripts/I2C-Scanner.ps1`
Сканирование I2C шины для обнаружения подключённых LoRa/CC1101/NRF24L01 модулей.

### `scripts/GPIO-Control.ps1`
Управление GPIO пинами M5Stack CARDPUTER ADV (INPUT/OUTPUT, чтение/запись).

---

## Документация / Documentation

| Файл / File | Описание / Description |
|---|---|
| [docs/RF-Commands.md](docs/RF-Commands.md) | Полный список RF/SubGHz команд Bruce firmware |
| [docs/GPIO-Pins.md](docs/GPIO-Pins.md) | Описание всех GPIO пинов устройства |
| [docs/I2C-Devices.md](docs/I2C-Devices.md) | I2C адреса и информация о модулях |
| [docs/Frequencies.md](docs/Frequencies.md) | Поддерживаемые частоты и региональные стандарты |
| [docs/Connection-Guide.md](docs/Connection-Guide.md) | Схемы подключения LoRa, CC1101, NRF24L01 |

---

## Примеры / Examples

```powershell
# Пример 1: Прослушивать 433 МГц
# Example 1: Listen at 433 MHz
.\examples\Listen-433MHz.ps1

# Пример 2: Отправить RF сигнал
# Example 2: Send RF signal
.\examples\Send-RF-Signal.ps1

# Пример 3: Сканировать I2C
# Example 3: Scan I2C
.\examples\Scan-I2C.ps1

# Пример 4: Управление GPIO светодиодом
# Example 4: Control GPIO LED
.\examples\GPIO-LED-Control.ps1
```

---

## Требования / Requirements

- **Windows** с PowerShell 5.1+ или PowerShell Core 7+
- **M5Stack CARDPUTER ADV** с прошивкой Bruce
- **COM-порт**: COM20 (или измените в скриптах)
- **Baud rate**: 115200
- **Модули**: LoRa SX127x, CC1101, или NRF24L01 (опционально)

---

## Установка / Installation

```powershell
# 1. Клонировать репозиторий / Clone the repository
git clone https://github.com/petarpetrof40-jpg/ESP32-LoRa-CC1101-NRF24L01.git
cd ESP32-LoRa-CC1101-NRF24L01

# 2. Разрешить выполнение скриптов (если нужно) / Allow script execution (if needed)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# 3. Запустить основной скрипт / Run the main script
.\scripts\M5Stack-RF-Commands.ps1
```

---

## Лицензия / License

MIT — см. [LICENSE](LICENSE)

---

## Контрибьюторы / Contributors

Вклад в проект приветствуется! Смотрите [CONTRIBUTING.md](CONTRIBUTING.md).  
Contributions are welcome! See [CONTRIBUTING.md](CONTRIBUTING.md).
