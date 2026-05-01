# GPIO-LED-Control.ps1
# Пример управления GPIO светодиодом через M5Stack CARDPUTER ADV
# Example of GPIO LED control via M5Stack CARDPUTER ADV
#
# Описание / Description:
#   Управляет светодиодом или другим GPIO устройством через
#   последовательный порт и прошивку Bruce.
#   Demonstrates LED blinking and on/off control.
#
# Использование / Usage:
#   .\GPIO-LED-Control.ps1                    # Мигание по умолчанию / Default blink
#   .\GPIO-LED-Control.ps1 -Pin 10 -Blink 10  # 10 миганий на GPIO 10
#   .\GPIO-LED-Control.ps1 -Pin 20 -On        # Включить GPIO 20
#   .\GPIO-LED-Control.ps1 -Pin 20 -Off       # Выключить GPIO 20
#
# Схема подключения / Wiring:
#   GPIO 10 → Резистор 330Ω → Анод LED → Катод LED → GND
#
# Автор / Author: petarpetrof40-jpg
# Лицензия / License: MIT

param(
    # COM порт / COM port
    [string]$ComPort = "COM20",
    # Номер GPIO пина / GPIO pin number
    [int]$Pin = 10,
    # Количество миганий / Number of blinks
    [int]$Blink = 5,
    # Интервал мигания в мс / Blink interval in ms
    [int]$IntervalMs = 500,
    # Просто включить / Just turn on
    [switch]$On,
    # Просто выключить / Just turn off
    [switch]$Off
)

Write-Host "================================================" -ForegroundColor Cyan
Write-Host " 💡 GPIO-LED-Control.ps1" -ForegroundColor Cyan
Write-Host " Управление GPIO / GPIO Control" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "   Пин / Pin: GPIO $Pin" -ForegroundColor Yellow
Write-Host ""

$port = $null

try {
    # Подключиться / Connect
    $port = New-Object System.IO.Ports.SerialPort($ComPort, 115200)
    $port.Encoding = [System.Text.Encoding]::ASCII
    $port.ReadTimeout = 500
    $port.Open()

    Write-Host "✅ Подключено / Connected: $ComPort" -ForegroundColor Green
    Write-Host ""

    # Вспомогательная функция / Helper function
    function Invoke-GPIO {
        param([string]$Cmd, [int]$WaitMs = 300)
        Write-Host ">>> $Cmd" -ForegroundColor DarkGray
        $port.WriteLine($Cmd)
        Start-Sleep -Milliseconds $WaitMs
        $r = $port.ReadExisting()
        if ($r -and $r.Trim()) { Write-Host "    $r" -ForegroundColor DarkGray }
    }

    # Шаг 1: Настроить пин как OUTPUT / Step 1: Set pin as OUTPUT
    Write-Host "⚙️  Настройка GPIO $Pin как OUTPUT / Setting GPIO $Pin as OUTPUT" -ForegroundColor Yellow
    Invoke-GPIO "gpio mode $Pin 1"

    if ($On) {
        # === ВКЛЮЧИТЬ / TURN ON ===
        Write-Host "💡 Включить GPIO $Pin / Turn ON GPIO $Pin" -ForegroundColor Green
        Invoke-GPIO "gpio set $Pin 1"
        Write-Host ""
        Write-Host "✅ GPIO $Pin = HIGH (ON)" -ForegroundColor Green

    } elseif ($Off) {
        # === ВЫКЛЮЧИТЬ / TURN OFF ===
        Write-Host "💡 Выключить GPIO $Pin / Turn OFF GPIO $Pin" -ForegroundColor Red
        Invoke-GPIO "gpio set $Pin 0"
        Write-Host ""
        Write-Host "✅ GPIO $Pin = LOW (OFF)" -ForegroundColor Gray

    } else {
        # === МИГАНИЕ / BLINK ===
        Write-Host "💡 Мигание / Blinking GPIO $Pin ($Blink раз/times, ${IntervalMs}мс/ms)" -ForegroundColor Magenta
        Write-Host ""

        for ($i = 1; $i -le $Blink; $i++) {
            # Включить светодиод / Turn LED on
            Write-Host "  [$i/$Blink] 💡 ON " -ForegroundColor Yellow -NoNewline
            $port.WriteLine("gpio set $Pin 1")
            Start-Sleep -Milliseconds $IntervalMs

            # Выключить светодиод / Turn LED off
            Write-Host "→ OFF" -ForegroundColor DarkGray
            $port.WriteLine("gpio set $Pin 0")
            Start-Sleep -Milliseconds $IntervalMs

            # Очистить буфер / Clear buffer
            $port.ReadExisting() | Out-Null
        }

        Write-Host ""
        Write-Host "================================================" -ForegroundColor Green
        Write-Host "✅ Мигание завершено! / Blinking complete!" -ForegroundColor Green
        Write-Host "   GPIO $Pin оставлен в состоянии OFF" -ForegroundColor Gray
        Write-Host "   GPIO $Pin left in OFF state" -ForegroundColor Gray
        Write-Host "================================================" -ForegroundColor Green

        # Показать дополнительные команды / Show additional commands
        Write-Host ""
        Write-Host "💡 Другие команды / Other commands:" -ForegroundColor DarkCyan
        Write-Host "   Включить / Turn ON  : gpio set $Pin 1" -ForegroundColor DarkGray
        Write-Host "   Выключить / Turn OFF : gpio set $Pin 0" -ForegroundColor DarkGray
        Write-Host "   Прочитать / Read     : gpio get $Pin" -ForegroundColor DarkGray
        Write-Host "   Режим INPUT / Mode   : gpio mode $Pin 0" -ForegroundColor DarkGray
    }

} catch [System.InvalidOperationException] {
    Write-Host "❌ Порт $ComPort недоступен / Port $ComPort not available" -ForegroundColor Red
    Write-Host "Подключите M5Stack CARDPUTER ADV к USB / Connect M5Stack CARDPUTER ADV to USB" -ForegroundColor Yellow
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
