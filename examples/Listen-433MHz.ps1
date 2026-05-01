# Listen-433MHz.ps1
# Пример прослушивания RF сигналов на 433 МГц
# Example of listening to RF signals at 433 MHz
#
# Описание / Description:
#   Простой пример прослушивания RF сигналов на 433.92 МГц
#   через M5Stack CARDPUTER ADV с прошивкой Bruce.
#
#   Simple example of listening to RF signals at 433.92 MHz
#   via M5Stack CARDPUTER ADV with Bruce firmware.
#
# Использование / Usage:
#   .\Listen-433MHz.ps1
#   .\Listen-433MHz.ps1 -Duration 10
#   .\Listen-433MHz.ps1 -Duration 30 -Raw
#
# Автор / Author: petarpetrof40-jpg
# Лицензия / License: MIT

param(
    # COM порт / COM port
    [string]$ComPort = "COM20",
    # Длительность в секундах / Duration in seconds
    [int]$Duration = 5,
    # RAW режим захвата / RAW capture mode
    [switch]$Raw
)

Write-Host "================================================" -ForegroundColor Cyan
Write-Host " 📡 Listen-433MHz.ps1" -ForegroundColor Cyan
Write-Host " Прослушивание 433 МГц / Listening at 433 MHz" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

$port = $null

try {
    # Подключиться к устройству / Connect to device
    $port = New-Object System.IO.Ports.SerialPort($ComPort, 115200)
    $port.Encoding = [System.Text.Encoding]::ASCII
    $port.ReadTimeout = 500
    $port.Open()

    Write-Host "✅ Подключено к $ComPort" -ForegroundColor Green
    Write-Host "✅ Connected to $ComPort" -ForegroundColor Green
    Write-Host ""

    # Выбрать режим прослушивания / Choose listening mode
    $durationMs = $Duration * 1000
    if ($Raw) {
        # RAW режим — захват необработанного сигнала / RAW mode — raw signal capture
        $command = "subghz rx raw $durationMs"
        Write-Host "📡 Режим: RAW (необработанный сигнал)" -ForegroundColor Yellow
        Write-Host "📡 Mode: RAW (raw signal capture)" -ForegroundColor Yellow
    } else {
        # Обычный режим / Normal mode
        $command = "subghz rx $durationMs"
        Write-Host "📡 Режим: Normal (декодированный)" -ForegroundColor Yellow
        Write-Host "📡 Mode: Normal (decoded)" -ForegroundColor Yellow
    }

    Write-Host "⏱️  Длительность / Duration: ${Duration}с / s" -ForegroundColor Yellow
    Write-Host "📻 Частота / Frequency: 433.92 МГц / MHz" -ForegroundColor Yellow
    Write-Host ""
    Write-Host ">>> $command" -ForegroundColor DarkGray

    # Отправить команду и ждать ответа / Send command and wait for response
    $port.WriteLine($command)

    Write-Host "⏳ Прослушиваю... / Listening..." -ForegroundColor Magenta
    $startTime = Get-Date
    $waitMs = $durationMs + 1500
    $received = ""

    # Читать данные в процессе прослушивания / Read data during listening
    while ((Get-Date) -lt $startTime.AddMilliseconds($waitMs)) {
        Start-Sleep -Milliseconds 200
        $chunk = $port.ReadExisting()
        if ($chunk) {
            $received += $chunk
            Write-Host $chunk -ForegroundColor White -NoNewline
        }
    }

    Write-Host ""
    Write-Host ""

    # Вывести результат / Output result
    if ($received -and $received.Trim()) {
        Write-Host "================================================" -ForegroundColor Green
        Write-Host "✅ Сигнал получен! / Signal received!" -ForegroundColor Green
        Write-Host "================================================" -ForegroundColor Green
        Write-Host "Данные / Data:" -ForegroundColor Yellow
        Write-Host $received -ForegroundColor Cyan
    } else {
        Write-Host "================================================" -ForegroundColor Gray
        Write-Host "⬜ Сигналов не обнаружено / No signals detected" -ForegroundColor Gray
        Write-Host "================================================" -ForegroundColor Gray
        Write-Host ""
        Write-Host "Советы / Tips:" -ForegroundColor Yellow
        Write-Host "  • Убедитесь, что CC1101/LoRa модуль подключён" -ForegroundColor DarkYellow
        Write-Host "  • Make sure CC1101/LoRa module is connected" -ForegroundColor DarkYellow
        Write-Host "  • Попробуйте нажать кнопку пульта рядом с антенной" -ForegroundColor DarkYellow
        Write-Host "  • Try pressing a remote button near the antenna" -ForegroundColor DarkYellow
        Write-Host "  • Увеличьте длительность: -Duration 15" -ForegroundColor DarkYellow
    }

} catch [System.InvalidOperationException] {
    Write-Host "❌ Порт $ComPort недоступен / Port $ComPort not available" -ForegroundColor Red
    Write-Host "Проверьте подключение устройства / Check device connection" -ForegroundColor Yellow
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
