# Scan-I2C.ps1
# Пример сканирования I2C устройств на M5Stack CARDPUTER ADV
# Example of scanning I2C devices on M5Stack CARDPUTER ADV
#
# Описание / Description:
#   Сканирует I2C шину и определяет подключённые устройства
#   (LoRa модули, сенсоры, дисплеи и другие).
#
#   Scans the I2C bus and identifies connected devices
#   (LoRa modules, sensors, displays, and others).
#
# Использование / Usage:
#   .\Scan-I2C.ps1
#   .\Scan-I2C.ps1 -Repeat 3
#
# Автор / Author: petarpetrof40-jpg
# Лицензия / License: MIT

param(
    # COM порт / COM port
    [string]$ComPort = "COM20",
    # Количество повторных сканирований / Repeat scan count
    [int]$Repeat = 1,
    # Интервал между сканированиями в сек / Interval between scans in sec
    [int]$IntervalSec = 5
)

Write-Host "================================================" -ForegroundColor Cyan
Write-Host " 🔍 Scan-I2C.ps1" -ForegroundColor Cyan
Write-Host " Сканирование I2C / I2C Device Scan" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

# База данных известных устройств / Known device database
$deviceDB = @{
    "0x3c" = @{ Name = "SSD1306/SH1106"; Desc = "OLED дисплей 128x64 / OLED Display" }
    "0x3d" = @{ Name = "SSD1306";        Desc = "OLED дисплей (alt addr) / OLED Display (alt)" }
    "0x40" = @{ Name = "INA219";         Desc = "Монитор тока/напряжения / Current/Voltage monitor" }
    "0x48" = @{ Name = "ADS1115";        Desc = "16-бит АЦП / 16-bit ADC" }
    "0x49" = @{ Name = "ADS1115";        Desc = "16-бит АЦП (alt) / 16-bit ADC (alt)" }
    "0x50" = @{ Name = "AT24C32";        Desc = "EEPROM 32Kbit" }
    "0x57" = @{ Name = "AT24C256";       Desc = "EEPROM 256Kbit" }
    "0x60" = @{ Name = "MPR121";         Desc = "Сенсорный контроллер / Touch controller" }
    "0x68" = @{ Name = "MPU6050/DS1307"; Desc = "IMU акселерометр или RTC / IMU or RTC" }
    "0x69" = @{ Name = "MPU6050";        Desc = "IMU акселерометр (alt) / IMU (alt)" }
    "0x76" = @{ Name = "BMP280/BME280";  Desc = "Давление+температура / Pressure+temperature" }
    "0x77" = @{ Name = "BMP280/BME280";  Desc = "Давление+температура (alt) / Pressure+temp (alt)" }
    "0x20" = @{ Name = "PCF8574";        Desc = "Расширитель GPIO / GPIO Expander" }
    "0x21" = @{ Name = "PCF8574";        Desc = "Расширитель GPIO (alt) / GPIO Expander (alt)" }
    "0x70" = @{ Name = "TCA9548A";       Desc = "I2C мультиплексор / I2C Multiplexer" }
    "0x10" = @{ Name = "Si4703";         Desc = "FM радио модуль / FM Radio module" }
}

$port = $null

try {
    # Подключиться / Connect
    $port = New-Object System.IO.Ports.SerialPort($ComPort, 115200)
    $port.Encoding = [System.Text.Encoding]::ASCII
    $port.ReadTimeout = 500
    $port.Open()

    Write-Host "✅ Подключено / Connected: $ComPort" -ForegroundColor Green
    Write-Host ""

    for ($scan = 1; $scan -le $Repeat; $scan++) {
        if ($Repeat -gt 1) {
            Write-Host "─── Сканирование / Scan $scan/$Repeat ───" -ForegroundColor DarkGray
        }

        # Отправить команду сканирования / Send scan command
        Write-Host ">>> i2c scan" -ForegroundColor DarkGray
        $port.WriteLine("i2c scan")
        Start-Sleep -Milliseconds 2000
        $response = $port.ReadExisting()

        Write-Host "📋 Ответ устройства / Device response:" -ForegroundColor Yellow
        Write-Host $response -ForegroundColor White
        Write-Host ""

        # Разбор адресов / Parse addresses
        $addresses = [regex]::Matches($response, '0x[0-9A-Fa-f]{2}') |
                     ForEach-Object { $_.Value.ToLower() } |
                     Sort-Object -Unique

        Write-Host "================================================" -ForegroundColor Cyan
        if ($addresses.Count -eq 0) {
            Write-Host "⬜ Устройств не найдено / No devices found" -ForegroundColor Gray
            Write-Host ""
            Write-Host "Проверьте:" -ForegroundColor Yellow
            Write-Host "  • Подключение SDA (GPIO 16) и SCL (GPIO 17)" -ForegroundColor DarkYellow
            Write-Host "  • Питание устройств (3.3V)" -ForegroundColor DarkYellow
            Write-Host "  • Наличие подтягивающих резисторов 4.7kΩ" -ForegroundColor DarkYellow
            Write-Host ""
            Write-Host "Check:" -ForegroundColor Yellow
            Write-Host "  • SDA (GPIO 16) and SCL (GPIO 17) connections" -ForegroundColor DarkYellow
            Write-Host "  • Device power (3.3V)" -ForegroundColor DarkYellow
            Write-Host "  • Pull-up resistors 4.7kΩ" -ForegroundColor DarkYellow
        } else {
            Write-Host "✅ Найдено устройств / Found devices: $($addresses.Count)" -ForegroundColor Green
            Write-Host ""

            foreach ($addr in $addresses) {
                $device = $deviceDB[$addr]
                if ($device) {
                    Write-Host "  📍 $($addr.ToUpper()) → $($device.Name)" -ForegroundColor Green
                    Write-Host "       $($device.Desc)" -ForegroundColor DarkGreen
                } else {
                    Write-Host "  📍 $($addr.ToUpper()) → ❓ Неизвестное / Unknown" -ForegroundColor Yellow
                }
            }
        }
        Write-Host "================================================" -ForegroundColor Cyan

        if ($scan -lt $Repeat) {
            Write-Host ""
            Write-Host "⏳ Следующий скан через ${IntervalSec}с / Next scan in ${IntervalSec}s..." -ForegroundColor Gray
            Start-Sleep -Seconds $IntervalSec
            Write-Host ""
        }
    }

} catch [System.InvalidOperationException] {
    Write-Host "❌ Порт $ComPort недоступен / Port $ComPort not available" -ForegroundColor Red
} catch {
    Write-Host "❌ Ошибка / Error: $_" -ForegroundColor Red
} finally {
    if ($port -and $port.IsOpen) {
        $port.Close()
        $port.Dispose()
        Write-Host ""
        Write-Host "🔌 Отключено / Disconnected" -ForegroundColor Gray
    }
}
