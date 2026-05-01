# I2C Устройства и Адреса
# I2C Devices and Addresses

Информация об I2C устройствах, совместимых с M5Stack CARDPUTER ADV.  
Information about I2C devices compatible with M5Stack CARDPUTER ADV.

---

## I2C Шина / I2C Bus

| Параметр | Значение |
|---|---|
| **SDA** | GPIO 16 |
| **SCL** | GPIO 17 |
| **Скорость / Speed** | 100 kHz (стандарт) / 400 kHz (fast) |
| **Питание / Power** | 3.3V |

---

## Сканирование I2C / I2C Scanning

### Команда Bruce firmware:

```
i2c scan
```

### PowerShell:

```powershell
$port.WriteLine("i2c scan")
Start-Sleep -Milliseconds 2000
$result = $port.ReadExisting()
Write-Host $result
```

---

## Таблица известных адресов / Known Address Table

| Адрес / Address | Устройство / Device | Описание |
|---|---|---|
| **0x3C** | SSD1306 / SH1106 | OLED дисплей 128x64 / OLED display |
| **0x3D** | SSD1306 (alt) | OLED дисплей (альтернативный адрес) |
| **0x40** | INA219 | Монитор тока/напряжения / Current/voltage monitor |
| **0x48** | ADS1115 | 16-бит АЦП / 16-bit ADC |
| **0x49** | ADS1115 (alt) | 16-бит АЦП (alt) |
| **0x50** | AT24C32 | EEPROM 32Kbit |
| **0x57** | AT24C256 | EEPROM 256Kbit |
| **0x60** | MPR121 | Сенсорный контроллер / Touch controller |
| **0x68** | MPU6050 / DS1307 | IMU / RTC часы |
| **0x69** | MPU6050 (alt) | IMU (альтернативный адрес) |
| **0x76** | BMP280 / BME280 | Давление, температура / Pressure, temperature |
| **0x77** | BMP280 / BME280 (alt) | Давление, температура (alt) |
| **0x20** | PCF8574 | Расширитель GPIO / GPIO expander |
| **0x21** | PCF8574 (alt) | Расширитель GPIO (alt) |
| **0x70** | TCA9548A | I2C мультиплексор / I2C multiplexer |

---

## RF Модули через I2C / RF Modules via I2C

### Примечание:

Большинство RF модулей используют **SPI**, а не I2C:
- **CC1101** → SPI
- **LoRa SX1276/SX1278** → SPI
- **NRF24L01** → SPI

Модули с **I2C** интерфейсом RF:
- **Si4703** (FM радио) — адрес 0x10
- **RFM95W** с I2C адаптером — нестандартно

### Проверка через I2C скан:

Если RF модуль найден на I2C, это означает:
1. Модуль использует I2C мост
2. Это другой тип модуля (не SX1276/CC1101)
3. Проверьте распиновку и документацию модуля

---

## Примеры работы с I2C / I2C Usage Examples

### Сканирование и идентификация:

```powershell
# Полное сканирование / Full scan
$port.WriteLine("i2c scan")
Start-Sleep -Milliseconds 2000
$result = $port.ReadExisting()

# Разбор адресов / Parse addresses
$addresses = [regex]::Matches($result, '0x[0-9A-Fa-f]{2}') | ForEach-Object { $_.Value }
Write-Host "Найдено устройств / Found devices: $($addresses.Count)"
foreach ($addr in $addresses) {
    Write-Host "  - $addr"
}
```

### Мониторинг I2C шины:

```powershell
# Периодическое сканирование / Periodic scanning
for ($i = 0; $i -lt 5; $i++) {
    Write-Host "Сканирование $($i+1)/5..."
    $port.WriteLine("i2c scan")
    Start-Sleep -Milliseconds 2000
    Write-Host $port.ReadExisting()
    Start-Sleep -Seconds 3
}
```

---

## Устранение неисправностей / Troubleshooting

| Проблема / Problem | Решение / Solution |
|---|---|
| Устройство не найдено | Проверьте питание (3.3V) и подключение SDA/SCL |
| Неправильный адрес | Проверьте перемычки на устройстве (A0, A1, A2) |
| Конфликт адресов | Используйте мультиплексор TCA9548A |
| Нестабильная связь | Добавьте подтягивающие резисторы 4.7кОм |
| Устройство зависло | Перезагрузите питание устройства |

---

## Подтягивающие резисторы / Pull-up Resistors

I2C шина требует подтягивающих резисторов к 3.3V:

```
GPIO 16 (SDA) ─── 4.7kΩ ─── 3.3V
GPIO 17 (SCL) ─── 4.7kΩ ─── 3.3V
```

> ℹ️ M5Stack CARDPUTER ADV уже имеет встроенные подтяжки.  
> ℹ️ M5Stack CARDPUTER ADV already has built-in pull-up resistors.
