# Listen-433MHz.ps1 - Listen for RF signals at 433 MHz

$COMPort = "COM20"
$BaudRate = 115200
$Duration = 5000

$serialPort = New-Object System.IO.Ports.SerialPort($COMPort, $BaudRate)
$serialPort.Open()

Write-Host "Listening at 433 MHz for 5 seconds..."
$serialPort.WriteLine("subghz rx $Duration")

Start-Sleep -Milliseconds ($Duration + 500)
$response = $serialPort.ReadExisting()
Write-Host "Received:
$response"

$serialPort.Close()
