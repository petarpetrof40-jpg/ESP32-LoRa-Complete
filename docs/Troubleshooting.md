# Troubleshooting Guide

## Connection Issues
- Verify COM port is correct (COM20)
- Check baud rate (115200)
- Ensure USB cable is properly connected

## RF Signal Problems
- Check antenna connections
- Verify frequency is correct
- Ensure modules are powered correctly

## I2C Scan Not Working
- Pull-up resistors may be needed
- Check SDA/SCL pins (GPIO21/GPIO22)
- Verify I2C address of devices

## PowerShell Script Errors
- Enable script execution: Set-ExecutionPolicy -ExecutionPolicy RemoteSigned
- Check .NET framework version
- Verify serial port access permissions
