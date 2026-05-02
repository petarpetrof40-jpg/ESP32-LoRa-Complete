# RF Частоты и Стандарты
# RF Frequencies and Standards

Поддерживаемые RF частоты и региональные стандарты для M5Stack CARDPUTER ADV.  
Supported RF frequencies and regional standards for M5Stack CARDPUTER ADV.

---

## Основные частоты / Main Frequencies

| Частота / Freq | Регион / Region | Применение / Application | Модуль / Module |
|---|---|---|---|
| **315 MHz** | США, Япония / USA, Japan | Гаражные ворота / Garage doors | CC1101, LoRa |
| **433.92 MHz** | Европа, Азия / Europe, Asia | Брелоки, датчики / Key fobs, sensors | CC1101, LoRa |
| **868 MHz** | Европа / Europe | LoRa IoT, умный дом / Smart home | LoRa SX127x |
| **915 MHz** | США, Австралия / USA, Australia | LoRa IoT | LoRa SX127x |
| **2.4 GHz** | Весь мир / Global | NRF24L01, WiFi, BLE | NRF24L01 |

---

## SubGHz диапазон / SubGHz Band

### 315 МГц

- **Регион**: США, Канада, Япония
- **Применение**: Автомобильные брелоки, гаражные ворота
- **Команда**: `subghz tx 0xFFFFFFFF 315000000 512 50`
- **Ширина канала**: 25–200 kHz

### 433 МГц

- **Регион**: Европа, Азия, Африка (ITU Region 1)
- **Применение**: Брелоки, датчики температуры, умный дом, сигнализации
- **Стандарт**: ISM (Industrial, Scientific, Medical) 433.05–434.79 MHz
- **Команды**:
  ```
  subghz rx 5000
  subghz tx 0xFFFFFFFF 433920000 512 50
  subghz tx 0xFFFFFFFF 433000000 512 50
  ```

### 868 МГц (Европа)

- **Регион**: Европа (ETSI EN 300 220)
- **Применение**: LoRaWAN, Z-Wave, умный дом
- **Диапазон**: 863–870 MHz
- **Команды**:
  ```
  subghz rx 5000          # предварительно настроить частоту
  subghz tx 0xDEADBEEF 868000000 512 50
  ```

### 915 МГц (США)

- **Регион**: США, Австралия, Бразилия (FCC Part 15)
- **Применение**: LoRaWAN, умный дом, промышленность
- **Диапазон**: 902–928 MHz
- **Команды**:
  ```
  subghz tx 0xDEADBEEF 915000000 512 50
  ```

---

## 2.4 ГГц диапазон / 2.4 GHz Band

### NRF24L01

- **Диапазон**: 2400–2525 MHz (126 каналов по 1 MHz)
- **Мощность**: до 0 dBm (1 mW)
- **Скорость**: 250 kbps, 1 Mbps, 2 Mbps
- **Протокол**: Enhanced ShockBurst (ESB)
- **Применение**: Беспроводные мыши/клавиатуры, IoT сенсоры

```powershell
# NRF24L01 — 2.4 ГГц
$port.WriteLine("subghz tx 0xDEADBEEF 2400000000 512 50")
```

---

## Протоколы кодирования / Encoding Protocols

| Протокол | TE (мкс) | Описание |
|---|---|---|
| **Princeton** | 512 | Стандартный для брелоков / Standard for key fobs |
| **OOK650** | 650 | Flipper Zero стандарт |
| **NEC** | 256/562 | ИК и некоторые RF / IR and some RF |
| **Keeloq** | 400 | Защищённые системы / Secure systems |
| **HCS301** | 400 | Microchip HCS серия |
| **PT2260** | 320 | Дешёвые пульты / Cheap remotes |

---

## Законодательство / Regulations

| Страна / Country | 433 МГц | 868 МГц | 915 МГц | 2.4 ГГц |
|---|---|---|---|---|
| 🇷🇺 Россия | ✅ | ✅ | ❌ | ✅ |
| 🇪🇺 Европа | ✅ | ✅ | ❌ | ✅ |
| 🇺🇸 США | ✅ | ❌ | ✅ | ✅ |
| 🇯🇵 Япония | ✅ | ❌ | ❌ | ✅ |
| 🇨🇳 Китай | ✅ | ❌ | ❌ | ✅ |

> ⚠️ **Предупреждение / Warning**: Всегда проверяйте местные законы перед использованием RF передатчиков.  
> ⚠️ **Warning**: Always check local regulations before using RF transmitters.

---

## Популярные LoRa каналы / Popular LoRa Channels

### EU868 (Европа)

| Канал | Частота | SF | BW |
|---|---|---|---|
| 0 | 868.1 MHz | 7–12 | 125 kHz |
| 1 | 868.3 MHz | 7–12 | 125 kHz |
| 2 | 868.5 MHz | 7–12 | 125 kHz |

### US915 (США)

| Канал | Частота |
|---|---|
| 0–7 | 902.3–903.7 MHz |
| 64 | 903.0 MHz (500 kHz) |

---

## Конвертер частот / Frequency Converter

```powershell
function ConvertTo-Hz {
    param([double]$MHz)
    return [long]($MHz * 1000000)
}

# Примеры / Examples:
ConvertTo-Hz 433.92   # = 433920000
ConvertTo-Hz 868.0    # = 868000000
ConvertTo-Hz 915.0    # = 915000000
ConvertTo-Hz 2400.0   # = 2400000000
```
