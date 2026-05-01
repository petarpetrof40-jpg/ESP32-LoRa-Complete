# RF-Listener.ps1
# Скрипт для прослушивания RF сигналов на разных частотах
# Script for listening to RF signals on different frequencies
#
# Использование / Usage:
#   .\RF-Listener.ps1 -Frequency 433 -Duration 10
#   .\RF-Listener.ps1 -Frequency 868 -Mode Raw
#
# Автор / Author: petarpetrof40-jpg
# Лицензия / License: MIT

param(
    # COM порт / COM port
    [string]$ComPort = "COM20",
    # Скорость / Baud rate
    [int]$BaudRate = 115200,
    # Частота в МГц / Frequency in MHz (433, 868, 915, 2400)
    [ValidateSet(433, 868, 915, 2400)]
    [int]$Frequency = 433,
    # Длительность прослушивания в секундах / Listen duration in seconds
    [int]$Duration = 5,
    # Режим / Mode: Normal или Raw
    [ValidateSet("Normal", "Raw")]
    [string]$Mode = "Normal",
    # Непрерывное прослушивание / Continuous listening
    [switch]$Continuous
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
        433  { return 433920000 }
        868  { return 868000000 }
        915  { return 915000000 }
        2400 { return 2400000000 }
        default { return $FreqMHz * 1000000 }
    }
}

function Start-RFListen {
    <#
    .SYNOPSIS
        Начать прослушивание RF сигналов
        Start listening for RF signals
    #>
    param(
        [System.IO.Ports.SerialPort]$Port,
        [int]$FreqMHz,
        [int]$DurationSec,
        [string]$ListenMode
    )

    $freqHz = Get-FrequencyHz -FreqMHz $FreqMHz
    $durationMs = $DurationSec * 1000
    $waitMs = $durationMs + 1000

    Write-Host "📡 Прослушивание $FreqMHz МГц ($ListenMode режим) в течение ${DurationSec}с..." -ForegroundColor Cyan
    Write-Host "📡 Listening at $FreqMHz MHz ($ListenMode mode) for ${DurationSec}s..." -ForegroundColor Cyan

    if ($ListenMode -eq "Raw") {
        # RAW режим — захват необработанного сигнала / RAW mode — capture raw signal
        $Port.WriteLine("subghz rx raw $durationMs")
    } else {
        # Обычный режим / Normal mode
        $Port.WriteLine("subghz rx $durationMs")
    }

    # Ждать завершения прослушивания / Wait for listening to complete
    $startTime = Get-Date
    $received = ""
    while ((Get-Date) -lt $startTime.AddMilliseconds($waitMs)) {
        Start-Sleep -Milliseconds 200
        $chunk = $Port.ReadExisting()
        if ($chunk) {
            $received += $chunk
            Write-Host $chunk -ForegroundColor White -NoNewline
        }
    }

    Write-Host ""
    return $received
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
    Write-Host "⚙️  Частота / Frequency: ${Frequency} МГц/MHz" -ForegroundColor Yellow
    Write-Host "⚙️  Режим / Mode: $Mode" -ForegroundColor Yellow
    Write-Host "⚙️  Длительность / Duration: ${Duration}с/s" -ForegroundColor Yellow
    Write-Host ""

    if ($Continuous) {
        # Непрерывное прослушивание / Continuous listening
        Write-Host "🔄 Непрерывное прослушивание. Нажмите Ctrl+C для остановки." -ForegroundColor Magenta
        Write-Host "🔄 Continuous listening. Press Ctrl+C to stop." -ForegroundColor Magenta
        $session = 1
        while ($true) {
            Write-Host "--- Сессия / Session $session ---" -ForegroundColor DarkGray
            $result = Start-RFListen -Port $port -FreqMHz $Frequency -DurationSec $Duration -ListenMode $Mode
            if ($result -and $result.Trim()) {
                Write-Host "✅ Сигнал обнаружен! / Signal detected!" -ForegroundColor Green
                Write-Host $result -ForegroundColor Cyan
            } else {
                Write-Host "⬜ Сигналов не обнаружено / No signals detected" -ForegroundColor Gray
            }
            $session++
        }
    } else {
        # Одиночное прослушивание / Single listening session
        $result = Start-RFListen -Port $port -FreqMHz $Frequency -DurationSec $Duration -ListenMode $Mode
        if ($result -and $result.Trim()) {
            Write-Host "✅ Сигнал получен! / Signal received!" -ForegroundColor Green
        } else {
            Write-Host "⬜ Сигналов не получено / No signals received" -ForegroundColor Gray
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
        Write-Host "🔌 Соединение закрыто / Connection closed" -ForegroundColor Gray
    }
}
