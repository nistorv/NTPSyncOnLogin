# NTPSyncOnLogin

## Overview
This is a basic powershell script that creates a task in the task scheduler that syncs time with the NTP servers on user login.

Mainly a way to handle the UTC time disparity when dual-booting Windows and Linux without directly changing the time registry in Windows (which is prone to breaking)

## Installation Steps
1. Install the file 
2. Open up powershell with administrative privileges and navigate to the directory
3. Run the following command:
```
Set-ExecutionPolicy Bypass -Scope Process; .\NTPSyncOnLogin.ps1
```
4. If prompted by [Exceution Policy Change](https:/go.microsoft.com/fwlink/?LinkID=135170), Choose: `[Y] Yes`


## Requirements
- PowerShell 5.1 or later
