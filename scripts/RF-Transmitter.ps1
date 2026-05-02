# RF-Transmitter.ps1
# Скрипт для отправки RF сигналов через M5Stack CARDPUTER ADV
# Script for transmitting RF signals via M5Stack CARDPUTER ADV
#
# Использование / Usage:
#   .\RF-Transmitter.ps1 -Frequency 433 -Data 0xFFFFFFFF
#   .\RF-Transmitter.ps1 -Frequency 868 -Data 0xDEADBEEF -Count 10
#   .\RF-Transmitter.ps1 -FromFile /ext/subghz/garage.sub
#
# Параметры subghz tx / subghz tx parameters:
#   subghz tx <data> <frequency_hz> <te_us> <count>
#   - data        : данные для отправки (hex) / data to send (hex)
#   - frequency_hz: частота в Гц / frequency in Hz
#   - te_us       : длительность элемента в мкс / element duration in microseconds
#   - count       : количество повторений / repeat count
#
# Автор / Author: petarpetrof40-jpg
# Лицензия / License: MIT

param(
    # COM порт / COM port
    [string]$ComPort = "COM20",
    # Скорость / Baud rate
    [int]$BaudRate = 115200,
    # Частота в МГц / Frequency in MHz
    [ValidateSet(315, 433, 868, 915, 2400)]
    [int]$Frequency = 433,
    # Данные для отправки (hex) / Data to send (hex)
    [string]$Data = "0xFFFFFFFF",
    # Длительность элемента в мкс / Element duration in microseconds (TE)
    [int]$TE = 512,
    # Количество повторений / Repeat count
    [int]$Count = 50,
    # Путь к файлу .sub / Path to .sub file
    [string]$FromFile = "",
    # Задержка между повторениями в мс / Delay between repeats in ms
    [int]$RepeatDelayMs = 200
)

# =============================================
# ФУНКЦИИ / FUNCTIONS
# =============================================

function Get-FrequencyHz {
    <#
    .SYNOPSIS
        Преобразовать МГц в Гц / Convert MHz to Hz
    #>
    param([int]$FreqMHz)
    switch ($FreqMHz) {
        315  { return 315000000 }
        433  { return 433920000 }
        868  { return 868000000 }
        915  { return 915000000 }
        2400 { return 2400000000 }
        default { return $FreqMHz * 1000000 }
    }
}

function Send-RFSignal {
    <#
    .SYNOPSIS
        Отправить RF сигнал с заданными параметрами
        Send RF signal with given parameters
    #>
    param(
        [System.IO.Ports.SerialPort]$Port,
        [string]$HexData,
        [long]$FreqHz,
        [int]$TeUs,
        [int]$RepeatCount
    )

    $command = "subghz tx $HexData $FreqHz $TeUs $RepeatCount"
    Write-Host "📤 Команда / Command: $command" -ForegroundColor Cyan
    $Port.WriteLine($command)
    Start-Sleep -Milliseconds ($RepeatCount * $TeUs / 500 + 1000)
    $response = $Port.ReadExisting()
    if ($response) {
        Write-Host $response -ForegroundColor White
    }
    return $response
}

function Send-RFFromFile {
    <#
    .SYNOPSIS
        Отправить RF сигнал из файла .sub
        Send RF signal from .sub file
    #>
    param(
        [System.IO.Ports.SerialPort]$Port,
        [string]$FilePath
    )

    $command = "subghz tx_from_file $FilePath"
    Write-Host "📤 Отправка из файла / Sending from file: $FilePath" -ForegroundColor Cyan
    $Port.WriteLine($command)
    Start-Sleep -Milliseconds 3000
    $response = $Port.ReadExisting()
    if ($response) {
        Write-Host $response -ForegroundColor White
    }
    return $response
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

    if ($FromFile -ne "") {
        # Отправить из файла .sub / Send from .sub file
        Write-Host "📁 Режим: из файла / Mode: from file" -ForegroundColor Yellow
        Send-RFFromFile -Port $port -FilePath $FromFile
    } else {
        # Отправить данные / Send data
        $freqHz = Get-FrequencyHz -FreqMHz $Frequency
        Write-Host "📤 Режим: данные / Mode: data" -ForegroundColor Yellow
        Write-Host "⚙️  Частота / Frequency: $Frequency МГц / MHz ($freqHz Гц/Hz)" -ForegroundColor Yellow
        Write-Host "⚙️  Данные / Data: $Data" -ForegroundColor Yellow
        Write-Host "⚙️  TE: ${TE} мкс/us" -ForegroundColor Yellow
        Write-Host "⚙️  Повторений / Repeats: $Count" -ForegroundColor Yellow
        Write-Host ""

        Send-RFSignal -Port $port -HexData $Data -FreqHz $freqHz -TeUs $TE -RepeatCount $Count
        Write-Host "✅ Сигнал отправлен! / Signal sent!" -ForegroundColor Green
    }

} catch [System.InvalidOperationException] {
    Write-Host "❌ Порт $ComPort недоступен / Port $ComPort not available" -ForegroundColor Red
} catch {
    Write-Host "❌ Ошибка / Error: $_" -ForegroundColor Red
} finally {
    if ($port -and $port.IsOpen) {
        $port.Close()
        $port.Dispose()
        Write-Host "🔌 Соединение закрыто / Connection closed" -ForegroundColor Gray
    }
}
