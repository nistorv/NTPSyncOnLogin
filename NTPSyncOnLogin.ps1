#Requires -Version 5.1

if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "script must be run with administrative privileges." -ForegroundColor Red
    exit 1
}

$taskName = "NTPSyncOnLogin"
$existing = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue

if ($existing) {
    # If task already exists in task scheduler
    Write-Host "$($taskName) already exists." -ForegroundColor Yellow
    
    $remove = Read-Host "remove $($taskName)? [yes / no]"

    if ($remove -eq 'yes') {
        try {
            Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
            Write-Host "$($taskName) removed from tasks." -ForegroundColor Green
        } catch {
            Write-Host "failed to remove tasks (is this run with admin perms?)." -ForegroundColor Red
        }
    }
} else {
    # install and do an immediate sync
    Write-Host "creating task $($taskName) in task scheduler."

    $syncCmd = "Start-Service W32Time; w32tm /resync /force"
    $psArgs = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command `"$syncCmd`""

    $action = New-ScheduledTaskAction -Execute "PowerShell.exe" -Argument $psArgs
    $trigger = New-ScheduledTaskTrigger -AtLogOn
    $settings = New-ScheduledTaskSettingsSet -RunOnlyIfNetworkAvailable -StartWhenAvailable
    $principal = New-ScheduledTaskPrincipal -RunLevel Highest -UserId $env:USERNAME

    try {
        Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Settings $settings -Principal $principal -Force | Out-Null
        Write-Host "task created." -ForegroundColor Green
    } catch {
        Write-Host "failed to create task (is this run with admin perms?)." -ForegroundColor Red
    }
    Write-Host "complete. time now syncs to NTP on every user login." -ForegroundColor Green
}
