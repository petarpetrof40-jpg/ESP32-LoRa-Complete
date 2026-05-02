# GPIO-Control.ps1 - Control GPIO pins

param(
    [string]$COMPort = "COM20",
    [int]$BaudRate = 115200,
    [int]$Pin = 2,
    [string]$State = "HIGH"
)

$serialPort = New-Object System.IO.Ports.SerialPort($COMPort, $BaudRate)
$serialPort.Open()

$command = "gpio set $Pin $State"
Write-Host "Executing: $command"
$serialPort.WriteLine($command)

Start-Sleep -Milliseconds 500
$response = $serialPort.ReadExisting()
Write-Host "Response: $response"

$serialPort.Close()
