# I2C-Scanner.ps1 - Scan I2C devices

param(
    [string]$COMPort = "COM20",
    [int]$BaudRate = 115200
)

$serialPort = New-Object System.IO.Ports.SerialPort($COMPort, $BaudRate)
$serialPort.Open()

Write-Host "Scanning I2C devices..."
$serialPort.WriteLine("i2c scan")

Start-Sleep -Milliseconds 1000
$response = $serialPort.ReadExisting()
Write-Host "I2C Devices Found:
$response"

$serialPort.Close()
