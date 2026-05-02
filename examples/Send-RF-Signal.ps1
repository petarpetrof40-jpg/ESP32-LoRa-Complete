# Send-RF-Signal.ps1 - Send RF signal

$COMPort = "COM20"
$BaudRate = 115200
$Frequency = "433920000"
$Data = "DEADBEEF"

$serialPort = New-Object System.IO.Ports.SerialPort($COMPort, $BaudRate)
$serialPort.Open()

$command = "subghz tx $Frequency $Data"
Write-Host "Sending: $command"
$serialPort.WriteLine($command)

Start-Sleep -Milliseconds 500
$response = $serialPort.ReadExisting()
Write-Host "Response: $response"

$serialPort.Close()
