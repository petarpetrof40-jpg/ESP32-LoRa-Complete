# M5Stack CARDPUTER ADV - Основной скрипт RF команд
# M5Stack CARDPUTER ADV - Main RF Commands Script
#
# Описание / Description:
#   Полный набор команд для управления RF модулями (LoRa, CC1101, NRF24L01)
#   Full command set for controlling RF modules (LoRa, CC1101, NRF24L01)
#
# Использование / Usage:
#   .\M5Stack-RF-Commands.ps1
#
# Требования / Requirements:
#   - M5Stack CARDPUTER ADV с прошивкой Bruce
#   - COM20, 115200 baud
#
# Автор / Author: petarpetrof40-jpg
# Дата / Date: 2026-05-01
# Лицензия / License: MIT

param(
    # COM порт / COM port (default: COM20)
    [string]$ComPort = "COM20",
    # Скорость / Baud rate
    [int]$BaudRate = 115200
)

# =============================================
# ИНИЦИАЛИЗАЦИЯ ПОРТА / PORT INITIALIZATION
# =============================================

$port = $null

try {
    $port = New-Object System.IO.Ports.SerialPort($ComPort, $BaudRate)
    $port.Encoding = [System.Text.Encoding]::ASCII
    $port.ReadTimeout = 3000
    $port.WriteTimeout = 3000
    $port.Open()

    Write-Host "✅ Подключено к $ComPort ($BaudRate baud)" -ForegroundColor Green
    Write-Host "✅ Connected to $ComPort ($BaudRate baud)" -ForegroundColor Green
    Write-Host ""

    # =============================================
    # ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ / HELPER FUNCTIONS
    # =============================================

    function Send-Command {
        <#
        .SYNOPSIS
            Отправить команду на устройство и получить ответ
            Send a command to the device and receive response
        .PARAMETER Command
            Команда для отправки / Command to send
        .PARAMETER DelayMs
            Задержка в мс / Delay in milliseconds
        #>
        param(
            [string]$Command,
            [int]$DelayMs = 800
        )
        Write-Host ">>> $Command" -ForegroundColor Cyan
        $port.WriteLine($Command)
        Start-Sleep -Milliseconds $DelayMs
        $response = $port.ReadExisting()
        if ($response) {
            Write-Host $response -ForegroundColor White
        }
        Write-Host ""
        return $response
    }

    function Show-Menu {
        Write-Host "========================================" -ForegroundColor Yellow
        Write-Host " M5Stack CARDPUTER ADV - RF Команды" -ForegroundColor Yellow
        Write-Host " M5Stack CARDPUTER ADV - RF Commands" -ForegroundColor Yellow
        Write-Host "========================================" -ForegroundColor Yellow
        Write-Host "1. SubGHz RX - Прослушать 433 МГц (5 сек)"
        Write-Host "2. SubGHz RX RAW - RAW режим 433 МГц"
        Write-Host "3. SubGHz TX - Отправить сигнал 433 МГц"
        Write-Host "4. SubGHz TX - Отправить сигнал 868 МГц"
        Write-Host "5. SubGHz TX - Отправить сигнал 915 МГц"
        Write-Host "6. SubGHz TX - Отправить сигнал 2.4 ГГц"
        Write-Host "7. I2C Scan - Сканировать устройства"
        Write-Host "8. GPIO - Управление пинами"
        Write-Host "9. Settings - Показать настройки"
        Write-Host "0. Выход / Exit"
        Write-Host "========================================" -ForegroundColor Yellow
    }

    # =============================================
    # RF / SubGHz КОМАНДЫ / RF / SubGHz COMMANDS
    # =============================================

    Write-Host "=== RF / SubGHz КОМАНДЫ / COMMANDS ===" -ForegroundColor Magenta

    # Прослушивание 433 МГц (5 секунд)
    # Listening at 433 MHz (5 seconds)
    Write-Host "📡 Прослушивание 433 МГц... / Listening at 433 MHz..." -ForegroundColor Yellow
    Send-Command "subghz rx 5000" 5500

    # Прослушивание в RAW режиме
    # Listening in RAW mode
    Write-Host "📡 RAW режим 433 МГц... / RAW mode 433 MHz..." -ForegroundColor Yellow
    Send-Command "subghz rx raw 5000" 5500

    # Отправить RF сигнал на 433.92 МГц
    # Send RF signal at 433.92 MHz
    Write-Host "📤 Отправка на 433.92 МГц... / Sending at 433.92 MHz..." -ForegroundColor Yellow
    Send-Command "subghz tx 0xFFFFFFFF 433920000 512 50"

    # Отправить RF сигнал на 868 МГц (Европа / Europe)
    Write-Host "📤 Отправка на 868 МГц (Европа)... / Sending at 868 MHz (Europe)..." -ForegroundColor Yellow
    Send-Command "subghz tx 0xDEADBEEF 868000000 512 50"

    # Отправить RF сигнал на 915 МГц (Америка / America)
    Write-Host "📤 Отправка на 915 МГц (Америка)... / Sending at 915 MHz (America)..." -ForegroundColor Yellow
    Send-Command "subghz tx 0xDEADBEEF 915000000 512 50"

    # Отправить RF сигнал на 2.4 ГГц (NRF24L01)
    Write-Host "📤 Отправка на 2.4 ГГц (NRF24L01)... / Sending at 2.4 GHz (NRF24L01)..." -ForegroundColor Yellow
    Send-Command "subghz tx 0xDEADBEEF 2400000000 512 50"

    # Отправить сигнал из файла / Send signal from file
    # Send-Command "subghz tx_from_file /ext/subghz/signal.sub"

    # =============================================
    # I2C СКАНИРОВАНИЕ / I2C SCANNING
    # =============================================

    Write-Host "=== I2C СКАНИРОВАНИЕ / I2C SCANNING ===" -ForegroundColor Magenta

    # Сканировать I2C шину для поиска модулей
    # Scan I2C bus to find modules
    Write-Host "🔍 Сканирование I2C... / Scanning I2C..." -ForegroundColor Yellow
    Send-Command "i2c scan" 1500

    # =============================================
    # GPIO УПРАВЛЕНИЕ / GPIO CONTROL
    # =============================================

    Write-Host "=== GPIO УПРАВЛЕНИЕ / GPIO CONTROL ===" -ForegroundColor Magenta

    # Установить GPIO 10 как OUTPUT (для питания модуля)
    # Set GPIO 10 as OUTPUT (for module power)
    Write-Host "⚡ Настройка GPIO 10 как OUTPUT..." -ForegroundColor Yellow
    Send-Command "gpio mode 10 1"

    # Включить GPIO 10 (питание ВКЛ)
    # Enable GPIO 10 (power ON)
    Write-Host "💡 GPIO 10 ON..." -ForegroundColor Yellow
    Send-Command "gpio set 10 1"
    Start-Sleep -Milliseconds 500

    # Выключить GPIO 10 (питание ВЫКЛ)
    # Disable GPIO 10 (power OFF)
    Write-Host "💡 GPIO 10 OFF..." -ForegroundColor Yellow
    Send-Command "gpio set 10 0"

    # Прочитать значение GPIO / Read GPIO value
    Write-Host "📖 Чтение GPIO 10... / Reading GPIO 10..." -ForegroundColor Yellow
    Send-Command "gpio get 10"

    # =============================================
    # НАСТРОЙКИ / SETTINGS
    # =============================================

    Write-Host "=== НАСТРОЙКИ / SETTINGS ===" -ForegroundColor Magenta

    # Показать все настройки / Show all settings
    Write-Host "⚙️  Настройки устройства... / Device settings..." -ForegroundColor Yellow
    Send-Command "settings" 1000

    Write-Host "✅ Все команды выполнены! / All commands executed!" -ForegroundColor Green

} catch {
    Write-Host "❌ Ошибка / Error: $_" -ForegroundColor Red
    Write-Host "Проверьте COM порт и подключение / Check COM port and connection" -ForegroundColor Yellow
} finally {
    # Закрыть соединение / Close connection
    if ($port -and $port.IsOpen) {
        $port.Close()
        $port.Dispose()
        Write-Host "🔌 Соединение закрыто / Connection closed" -ForegroundColor Gray
    }
}
