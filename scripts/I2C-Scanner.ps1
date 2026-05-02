# I2C-Scanner.ps1
# Скрипт для сканирования I2C устройств на M5Stack CARDPUTER ADV
# Script for scanning I2C devices on M5Stack CARDPUTER ADV
#
# Поддерживаемые устройства / Supported devices:
#   - LoRa SX1276/SX1278  (обычно через SPI, но проверяется)
#   - CC1101              (обычно через SPI, но проверяется)
#   - NRF24L01            (SPI 2.4 ГГц)
#   - Дисплей / Display   (0x3C, 0x3D - SSD1306/SH1106)
#   - IMU датчик / sensor (0x68, 0x69 - MPU6050)
#   - EEPROM              (0x50-0x57)
#
# Использование / Usage:
#   .\I2C-Scanner.ps1
#   .\I2C-Scanner.ps1 -ComPort COM5
#
# Автор / Author: petarpetrof40-jpg
# Лицензия / License: MIT

param(
    # COM порт / COM port
    [string]$ComPort = "COM20",
    # Скорость / Baud rate
    [int]$BaudRate = 115200,
    # Повторить сканирование / Repeat scan
    [int]$ScanCount = 1,
    # Задержка между сканированиями в секундах / Delay between scans in seconds
    [int]$ScanIntervalSec = 3
)

# =============================================
# ИЗВЕСТНЫЕ I2C АДРЕСА / KNOWN I2C ADDRESSES
# =============================================

$knownDevices = @{
    "0x3C" = "OLED дисплей SSD1306/SH1106 (128x64) / OLED Display"
    "0x3D" = "OLED дисплей SSD1306 (альтернативный адрес) / OLED Display (alt)"
    "0x68" = "IMU MPU6050/MPU9250 или RTC DS1307 / IMU or RTC"
    "0x69" = "IMU MPU6050 (альтернативный адрес) / IMU (alt address)"
    "0x76" = "Датчик давления BMP280/BME280 / Pressure sensor"
    "0x77" = "Датчик давления BMP280/BME280 (alt) / Pressure sensor (alt)"
    "0x48" = "АЦП ADS1115 / ADC"
    "0x49" = "АЦП ADS1115 (alt) / ADC (alt)"
    "0x50" = "EEPROM AT24C / EEPROM"
    "0x20" = "Расширитель GPIO PCF8574 / GPIO Expander"
    "0x21" = "Расширитель GPIO PCF8574 (alt) / GPIO Expander (alt)"
    "0x40" = "INA219 монитор тока / Current monitor"
    "0x70" = "Мультиплексор TCA9548A / Multiplexer"
}

# =============================================
# ФУНКЦИИ / FUNCTIONS
# =============================================

function Invoke-I2CScan {
    <#
    .SYNOPSIS
        Выполнить сканирование I2C шины
        Perform I2C bus scan
    #>
    param(
        [System.IO.Ports.SerialPort]$Port
    )

    Write-Host "🔍 Сканирование I2C шины... / Scanning I2C bus..." -ForegroundColor Cyan
    $Port.WriteLine("i2c scan")
    Start-Sleep -Milliseconds 2000
    $response = $Port.ReadExisting()
    return $response
}

function Parse-I2CAddresses {
    <#
    .SYNOPSIS
        Извлечь I2C адреса из ответа устройства
        Parse I2C addresses from device response
    #>
    param([string]$Response)

    $addresses = @()
    # Ищем шестнадцатеричные адреса в формате 0x## / Find hex addresses in 0x## format
    $matches = [regex]::Matches($Response, '0x[0-9A-Fa-f]{2}')
    foreach ($match in $matches) {
        $addresses += $match.Value.ToUpper()
    }
    return $addresses
}

function Show-DeviceInfo {
    <#
    .SYNOPSIS
        Показать информацию об обнаруженных устройствах
        Show info about detected devices
    #>
    param([string[]]$Addresses)

    if ($Addresses.Count -eq 0) {
        Write-Host "⬜ Устройства не найдены / No devices found" -ForegroundColor Gray
        Write-Host "   Проверьте подключение и питание модулей" -ForegroundColor DarkYellow
        Write-Host "   Check module connections and power supply" -ForegroundColor DarkYellow
        return
    }

    Write-Host "✅ Найдено устройств / Devices found: $($Addresses.Count)" -ForegroundColor Green
    Write-Host ""

    foreach ($addr in $Addresses) {
        $addrKey = $addr.ToLower() -replace "0X", "0x"
        $info = $knownDevices[$addrKey]
        if ($info) {
            Write-Host "  📍 $addr → $info" -ForegroundColor Green
        } else {
            Write-Host "  📍 $addr → Неизвестное устройство / Unknown device" -ForegroundColor Yellow
        }
    }
}

# =============================================
# ОСНОВНОЙ КОД / MAIN CODE
# =============================================

$port = $null

try {
    $port = New-Object System.IO.Ports.SerialPort($ComPort, $BaudRate)
    $port.Encoding = [System.Text.Encoding]::ASCII
    $port.ReadTimeout = 500
    $port.Open()

    Write-Host "✅ Подключено к $ComPort / Connected to $ComPort" -ForegroundColor Green
    Write-Host ""

    for ($i = 1; $i -le $ScanCount; $i++) {
        if ($ScanCount -gt 1) {
            Write-Host "--- Скан / Scan $i из/of $ScanCount ---" -ForegroundColor DarkGray
        }

        $response = Invoke-I2CScan -Port $port

        Write-Host "📋 Ответ устройства / Device response:" -ForegroundColor Yellow
        Write-Host $response -ForegroundColor White
        Write-Host ""

        # Разбор и отображение найденных устройств
        # Parse and display found devices
        $addresses = Parse-I2CAddresses -Response $response
        Show-DeviceInfo -Addresses $addresses

        if ($i -lt $ScanCount) {
            Write-Host ""
            Write-Host "⏳ Следующий скан через ${ScanIntervalSec}с / Next scan in ${ScanIntervalSec}s..." -ForegroundColor Gray
            Start-Sleep -Seconds $ScanIntervalSec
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
        Write-Host "🔌 Соединение закрыто / Connection closed" -ForegroundColor Gray
    }
}
