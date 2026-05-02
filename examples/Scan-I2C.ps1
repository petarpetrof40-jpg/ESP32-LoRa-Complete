# Scan-I2C.ps1 - Scan for I2C devices

$COMPort = "COM20"
$BaudRate = 115200

$serialPort = New-Object System.IO.Ports.SerialPort($COMPort, $BaudRate)
$serialPort.Open()

Write-Host "Scanning I2C bus..."
$serialPort.WriteLine("i2c scan")

Start-Sleep -Milliseconds 1000
$response = $serialPort.ReadExisting()
Write-Host "Found devices:
$response"

$serialPort.Close()
