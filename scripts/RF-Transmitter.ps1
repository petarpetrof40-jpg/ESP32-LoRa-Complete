# RF-Transmitter.ps1 - Send RF signals

param(
    [string]$COMPort = "COM20",
    [int]$BaudRate = 115200,
    [string]$Frequency = "433920000",
    [string]$Data = "FF00FF00"
)

$serialPort = New-Object System.IO.Ports.SerialPort($COMPort, $BaudRate)
$serialPort.Open()

$command = "subghz tx $Frequency $Data"
Write-Host "Sending: $command"
$serialPort.WriteLine($command)

Start-Sleep -Milliseconds 500
$response = $serialPort.ReadExisting()
Write-Host "Response: $response"

$serialPort.Close()
