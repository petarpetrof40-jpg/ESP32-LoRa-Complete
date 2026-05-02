# GPIO Пины M5Stack CARDPUTER ADV
# GPIO Pins — M5Stack CARDPUTER ADV

Описание GPIO пинов M5Stack CARDPUTER ADV (ESP32-S3).  
GPIO pin description for M5Stack CARDPUTER ADV (ESP32-S3).

---

## Основные GPIO пины / Main GPIO Pins

| GPIO | Функция / Function | Описание |
|---|---|---|
| GPIO 0  | BOOT | Кнопка загрузки / Boot button |
| GPIO 1  | UART TX | Последовательный порт TX / Serial TX |
| GPIO 2  | SD_CS | Chip Select для SD карты / SD card CS |
| GPIO 3  | UART RX | Последовательный порт RX / Serial RX |
| GPIO 4  | KB_ROW0 | Строка клавиатуры 0 / Keyboard row 0 |
| GPIO 5  | KB_ROW1 | Строка клавиатуры 1 / Keyboard row 1 |
| GPIO 6  | KB_ROW2 | Строка клавиатуры 2 / Keyboard row 2 |
| GPIO 7  | KB_ROW3 | Строка клавиатуры 3 / Keyboard row 3 |
| GPIO 8  | KB_ROW4 | Строка клавиатуры 4 / Keyboard row 4 |
| GPIO 9  | KB_COL0 | Столбец клавиатуры 0 / Keyboard col 0 |
| GPIO 10 | **SPI CS / GPIO** | Доступен для модулей / Available for modules |
| GPIO 11 | SPI MOSI | SPI данные / SPI data |
| GPIO 12 | SPI CLK | SPI тактирование / SPI clock |
| GPIO 13 | SPI MISO | SPI данные обратно / SPI data back |
| GPIO 14 | KB_COL1 | Столбец клавиатуры / Keyboard col |
| GPIO 15 | KB_COL2 | Столбец клавиатуры / Keyboard col |
| GPIO 16 | I2C SDA | I2C данные / I2C data |
| GPIO 17 | I2C SCL | I2C тактирование / I2C clock |
| GPIO 18 | USB D- | USB данные / USB data |
| GPIO 19 | USB D+ | USB данные / USB data |
| GPIO 20 | **Свободный / Free** | Доступен для внешних модулей |
| GPIO 21 | LCD BL | Подсветка дисплея / LCD backlight |
| GPIO 38 | LCD RST | Сброс дисплея / LCD reset |
| GPIO 39 | LCD CS | Chip Select дисплея / LCD CS |
| GPIO 40 | LCD DC | Данные/Команды дисплея / LCD DC |
| GPIO 41 | LCD SCK | Тактирование дисплея / LCD clock |
| GPIO 42 | LCD MOSI | Данные дисплея / LCD data |
| GPIO 43 | UART0 TX | USB/Serial TX |
| GPIO 44 | UART0 RX | USB/Serial RX |

---

## Пины для RF модулей / RF Module Pins

### CC1101 (SPI)

```
CC1101 PIN  →  M5Stack GPIO
VCC (3.3V)  →  3.3V
GND         →  GND
SCK         →  GPIO 12 (SPI CLK)
MOSI        →  GPIO 11 (SPI MOSI)
MISO        →  GPIO 13 (SPI MISO)
CSN/CS      →  GPIO 10 (SPI CS)
GDO0        →  GPIO 20 (опционально / optional)
GDO2        →  GPIO 21 (опционально / optional)
```

### LoRa SX1276/SX1278 (SPI)

```
LoRa PIN    →  M5Stack GPIO
VCC (3.3V)  →  3.3V
GND         →  GND
SCK         →  GPIO 12 (SPI CLK)
MOSI        →  GPIO 11 (SPI MOSI)
MISO        →  GPIO 13 (SPI MISO)
NSS/CS      →  GPIO 10 (SPI CS)
RST         →  GPIO 20 (сброс / reset)
DIO0/IRQ    →  GPIO 4  (прерывание / interrupt)
```

### NRF24L01 (SPI)

```
NRF24 PIN   →  M5Stack GPIO
VCC (3.3V)  →  3.3V (с конденсатором / with capacitor!)
GND         →  GND
SCK         →  GPIO 12 (SPI CLK)
MOSI        →  GPIO 11 (SPI MOSI)
MISO        →  GPIO 13 (SPI MISO)
CSN         →  GPIO 10 (SPI CS)
CE          →  GPIO 20 (Chip Enable)
IRQ         →  GPIO 4  (опционально / optional)
```

---

## Управление GPIO через Bruce / GPIO Control via Bruce

```powershell
# Настроить GPIO 10 как OUTPUT
$port.WriteLine("gpio mode 10 1")

# Включить GPIO 10 (HIGH)
$port.WriteLine("gpio set 10 1")

# Выключить GPIO 10 (LOW)
$port.WriteLine("gpio set 10 0")

# Прочитать GPIO 10
$port.WriteLine("gpio get 10")

# Настроить GPIO 20 как INPUT
$port.WriteLine("gpio mode 20 0")

# Прочитать GPIO 20
$port.WriteLine("gpio get 20")
```

---

## Порты расширения / Expansion Ports

### Grove / STEMMA QT Разъём

| Пин | Сигнал |
|---|---|
| 1 | GND |
| 2 | 3.3V |
| 3 | GPIO 16 (SDA) |
| 4 | GPIO 17 (SCL) |

### USB-C

Используется для питания и последовательной связи (USB CDC).  
Used for power and serial communication (USB CDC).

- **COM порт**: обычно COM20 на Windows / usually COM20 on Windows
- **Baudrate**: 115200

---

## Важные замечания / Important Notes

⚠️ **Напряжение**: Все GPIO пины работают на **3.3V**. Не подключайте 5V устройства напрямую!  
⚠️ **Voltage**: All GPIO pins operate at **3.3V**. Do not connect 5V devices directly!

⚠️ **Ток**: Максимальный ток GPIO пина — **40 мА**. Используйте транзисторы для нагрузок.  
⚠️ **Current**: Maximum GPIO pin current is **40 mA**. Use transistors for loads.

⚠️ **NRF24L01**: Требует конденсатор 100мкФ на питании для стабильной работы.  
⚠️ **NRF24L01**: Requires 100µF capacitor on power for stable operation.
