# Send-RF-Signal.ps1
# Пример отправки RF сигнала через M5Stack CARDPUTER ADV
# Example of sending RF signal via M5Stack CARDPUTER ADV
#
# Описание / Description:
#   Отправляет RF сигнал на выбранной частоте.
#   Sends RF signal on selected frequency.
#
# Использование / Usage:
#   .\Send-RF-Signal.ps1
#   .\Send-RF-Signal.ps1 -Frequency 868 -Data 0xDEADBEEF
#   .\Send-RF-Signal.ps1 -Frequency 915 -Count 100
#
# Автор / Author: petarpetrof40-jpg
# Лицензия / License: MIT

param(
    # COM порт / COM port
    [string]$ComPort = "COM20",
    # Частота в МГц / Frequency in MHz
    [ValidateSet(315, 433, 868, 915)]
    [int]$Frequency = 433,
    # Данные для отправки (hex) / Data to send (hex)
    [string]$Data = "0xFFFFFFFF",
    # Количество повторений / Repeat count
    [int]$Count = 50,
    # TE длительность элемента в мкс / TE element duration in microseconds
    [int]$TE = 512
)

Write-Host "================================================" -ForegroundColor Cyan
Write-Host " 📤 Send-RF-Signal.ps1" -ForegroundColor Cyan
Write-Host " Отправка RF сигнала / Sending RF Signal" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

# Таблица частот / Frequency table
$freqTable = @{
    315 = 315000000
    433 = 433920000
    868 = 868000000
    915 = 915000000
}

$freqHz = $freqTable[$Frequency]

Write-Host "⚙️  Параметры / Parameters:" -ForegroundColor Yellow
Write-Host "   Частота / Frequency : $Frequency МГц/MHz ($freqHz Гц/Hz)" -ForegroundColor White
Write-Host "   Данные / Data       : $Data" -ForegroundColor White
Write-Host "   Повторений / Count  : $Count" -ForegroundColor White
Write-Host "   TE                  : $TE мкс/µs" -ForegroundColor White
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

    # Сформировать команду / Build command
    $command = "subghz tx $Data $freqHz $TE $Count"
    Write-Host ">>> $command" -ForegroundColor DarkGray
    Write-Host ""

    # Отправить команду / Send command
    $port.WriteLine($command)
    Write-Host "📤 Отправляю сигнал... / Sending signal..." -ForegroundColor Magenta

    # Рассчитать время ожидания / Calculate wait time
    $estimatedMs = [int]($Count * $TE * 2 / 1000) + 1000
    if ($estimatedMs -lt 1500) { $estimatedMs = 1500 }

    Start-Sleep -Milliseconds $estimatedMs

    $response = $port.ReadExisting()
    if ($response) {
        Write-Host "📋 Ответ / Response:" -ForegroundColor Yellow
        Write-Host $response -ForegroundColor White
    }

    Write-Host ""
    Write-Host "================================================" -ForegroundColor Green
    Write-Host "✅ Сигнал отправлен! / Signal sent!" -ForegroundColor Green
    Write-Host "================================================" -ForegroundColor Green

    # Показать дополнительные примеры / Show additional examples
    Write-Host ""
    Write-Host "💡 Другие частоты / Other frequencies:" -ForegroundColor DarkCyan
    Write-Host "   315 МГц : subghz tx $Data 315000000 $TE $Count" -ForegroundColor DarkGray
    Write-Host "   433 МГц : subghz tx $Data 433920000 $TE $Count" -ForegroundColor DarkGray
    Write-Host "   868 МГц : subghz tx $Data 868000000 $TE $Count" -ForegroundColor DarkGray
    Write-Host "   915 МГц : subghz tx $Data 915000000 $TE $Count" -ForegroundColor DarkGray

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
