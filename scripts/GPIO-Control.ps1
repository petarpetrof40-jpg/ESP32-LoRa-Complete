# GPIO-Control.ps1
# Скрипт для управления GPIO пинами M5Stack CARDPUTER ADV
# Script for controlling GPIO pins on M5Stack CARDPUTER ADV
#
# Команды GPIO Bruce firmware / Bruce firmware GPIO commands:
#   gpio mode <pin> <0|1>   - установить режим INPUT(0) или OUTPUT(1)
#   gpio set  <pin> <0|1>   - установить значение LOW(0) или HIGH(1)
#   gpio get  <pin>          - прочитать значение пина
#
# Использование / Usage:
#   .\GPIO-Control.ps1 -Pin 10 -Action Set -Value 1
#   .\GPIO-Control.ps1 -Pin 10 -Action Get
#   .\GPIO-Control.ps1 -Pin 10 -Action Blink -Count 5
#
# Автор / Author: petarpetrof40-jpg
# Лицензия / License: MIT

param(
    # COM порт / COM port
    [string]$ComPort = "COM20",
    # Скорость / Baud rate
    [int]$BaudRate = 115200,
    # Номер GPIO пина / GPIO pin number
    [int]$Pin = 10,
    # Действие / Action: Mode, Set, Get, Blink
    [ValidateSet("Mode", "Set", "Get", "Blink", "Interactive")]
    [string]$Action = "Interactive",
    # Значение / Value (0 или/or 1)
    [ValidateSet(0, 1)]
    [int]$Value = 0,
    # Режим пина / Pin mode (0=INPUT, 1=OUTPUT)
    [ValidateSet(0, 1)]
    [int]$PinMode = 1,
    # Количество миганий / Blink count
    [int]$BlinkCount = 5,
    # Интервал мигания в мс / Blink interval in ms
    [int]$BlinkIntervalMs = 500
)

# =============================================
# ФУНКЦИИ / FUNCTIONS
# =============================================

function Send-GPIOCommand {
    <#
    .SYNOPSIS
        Отправить команду GPIO / Send GPIO command
    #>
    param(
        [System.IO.Ports.SerialPort]$Port,
        [string]$Command,
        [int]$DelayMs = 300
    )
    Write-Host ">>> $Command" -ForegroundColor Cyan
    $Port.WriteLine($Command)
    Start-Sleep -Milliseconds $DelayMs
    $response = $Port.ReadExisting()
    if ($response) {
        Write-Host $response -ForegroundColor White
    }
    return $response
}

function Set-GPIOMode {
    <#
    .SYNOPSIS
        Установить режим GPIO пина / Set GPIO pin mode
    #>
    param(
        [System.IO.Ports.SerialPort]$Port,
        [int]$PinNumber,
        [int]$Mode  # 0=INPUT, 1=OUTPUT
    )
    $modeStr = if ($Mode -eq 1) { "OUTPUT" } else { "INPUT" }
    Write-Host "⚙️  Настройка GPIO $PinNumber как $modeStr" -ForegroundColor Yellow
    return Send-GPIOCommand -Port $Port -Command "gpio mode $PinNumber $Mode"
}

function Set-GPIOValue {
    <#
    .SYNOPSIS
        Установить значение GPIO пина / Set GPIO pin value
    #>
    param(
        [System.IO.Ports.SerialPort]$Port,
        [int]$PinNumber,
        [int]$Val  # 0=LOW, 1=HIGH
    )
    $stateStr = if ($Val -eq 1) { "HIGH (ON)" } else { "LOW (OFF)" }
    Write-Host "💡 GPIO $PinNumber → $stateStr" -ForegroundColor Yellow
    return Send-GPIOCommand -Port $Port -Command "gpio set $PinNumber $Val"
}

function Get-GPIOValue {
    <#
    .SYNOPSIS
        Прочитать значение GPIO пина / Read GPIO pin value
    #>
    param(
        [System.IO.Ports.SerialPort]$Port,
        [int]$PinNumber
    )
    Write-Host "📖 Чтение GPIO $PinNumber / Reading GPIO $PinNumber" -ForegroundColor Yellow
    $response = Send-GPIOCommand -Port $Port -Command "gpio get $PinNumber"
    return $response
}

function Start-GPIOBlink {
    <#
    .SYNOPSIS
        Мигать GPIO пином / Blink GPIO pin
    #>
    param(
        [System.IO.Ports.SerialPort]$Port,
        [int]$PinNumber,
        [int]$Count,
        [int]$IntervalMs
    )
    # Сначала настроить как OUTPUT / First set as OUTPUT
    Set-GPIOMode -Port $Port -PinNumber $PinNumber -Mode 1 | Out-Null

    Write-Host "💡 Мигание GPIO $PinNumber ($Count раз, интервал ${IntervalMs}мс)" -ForegroundColor Magenta
    Write-Host "💡 Blinking GPIO $PinNumber ($Count times, interval ${IntervalMs}ms)" -ForegroundColor Magenta

    for ($i = 1; $i -le $Count; $i++) {
        Write-Host "  Мигание / Blink $i/$Count" -ForegroundColor DarkGray
        Set-GPIOValue -Port $Port -PinNumber $PinNumber -Val 1 | Out-Null
        Start-Sleep -Milliseconds $IntervalMs
        Set-GPIOValue -Port $Port -PinNumber $PinNumber -Val 0 | Out-Null
        Start-Sleep -Milliseconds $IntervalMs
    }
    Write-Host "✅ Мигание завершено / Blinking complete" -ForegroundColor Green
}

function Show-InteractiveMenu {
    <#
    .SYNOPSIS
        Показать интерактивное меню / Show interactive menu
    #>
    param(
        [System.IO.Ports.SerialPort]$Port,
        [int]$DefaultPin
    )

    while ($true) {
        Write-Host ""
        Write-Host "=== GPIO Управление / Control (Пин/Pin: $DefaultPin) ===" -ForegroundColor Yellow
        Write-Host "1. Режим OUTPUT / Set OUTPUT mode"
        Write-Host "2. Режим INPUT / Set INPUT mode"
        Write-Host "3. Установить HIGH (ON)"
        Write-Host "4. Установить LOW (OFF)"
        Write-Host "5. Прочитать значение / Read value"
        Write-Host "6. Мигание / Blink (5 раз/times)"
        Write-Host "7. Сменить пин / Change pin"
        Write-Host "0. Выход / Exit"
        Write-Host ""

        $choice = Read-Host "Выбор / Choice"

        switch ($choice) {
            "1" { Set-GPIOMode -Port $Port -PinNumber $DefaultPin -Mode 1 }
            "2" { Set-GPIOMode -Port $Port -PinNumber $DefaultPin -Mode 0 }
            "3" { Set-GPIOValue -Port $Port -PinNumber $DefaultPin -Val 1 }
            "4" { Set-GPIOValue -Port $Port -PinNumber $DefaultPin -Val 0 }
            "5" { Get-GPIOValue -Port $Port -PinNumber $DefaultPin }
            "6" { Start-GPIOBlink -Port $Port -PinNumber $DefaultPin -Count 5 -IntervalMs 500 }
            "7" {
                $newPin = Read-Host "Введите номер пина / Enter pin number"
                $DefaultPin = [int]$newPin
                Write-Host "✅ Пин изменён на / Pin changed to $DefaultPin" -ForegroundColor Green
            }
            "0" { break }
            default { Write-Host "❓ Неверный выбор / Invalid choice" -ForegroundColor Red }
        }

        if ($choice -eq "0") { break }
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

    switch ($Action) {
        "Mode" {
            Set-GPIOMode -Port $port -PinNumber $Pin -Mode $PinMode
        }
        "Set" {
            # Сначала настроить как OUTPUT / First set as OUTPUT
            Set-GPIOMode -Port $port -PinNumber $Pin -Mode 1 | Out-Null
            Set-GPIOValue -Port $port -PinNumber $Pin -Val $Value
        }
        "Get" {
            Get-GPIOValue -Port $port -PinNumber $Pin
        }
        "Blink" {
            Start-GPIOBlink -Port $port -PinNumber $Pin -Count $BlinkCount -IntervalMs $BlinkIntervalMs
        }
        "Interactive" {
            Show-InteractiveMenu -Port $port -DefaultPin $Pin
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
