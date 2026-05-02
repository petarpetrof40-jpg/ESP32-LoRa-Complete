# GPIO-LED-Control.ps1 - Control LED via GPIO

$COMPort = "COM20"
$BaudRate = 115200
$LEDPin = 2

$serialPort = New-Object System.IO.Ports.SerialPort($COMPort, $BaudRate)
$serialPort.Open()

for ($i = 0; $i -lt 5; $i++) {
    Write-Host "LED ON"
    $serialPort.WriteLine("gpio set $LEDPin HIGH")
    Start-Sleep -Seconds 1
    
    Write-Host "LED OFF"
    $serialPort.WriteLine("gpio set $LEDPin LOW")
    Start-Sleep -Seconds 1
}

$serialPort.Close()
