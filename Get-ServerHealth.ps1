<#
.SYNOPSIS
  Quick health report for one or more Windows servers.
.DESCRIPTION
  Collects uptime, low disk space, stopped automatic services, and recent
  critical/error System events, then exports a CSV report.
.EXAMPLE
  .\Get-ServerHealth.ps1 -ComputerName SRV01,SRV02 -DiskWarnPercent 15
#>
param(
    [string[]]$ComputerName = $env:COMPUTERNAME,
    [int]$DiskWarnPercent = 15,
    [int]$EventHours = 24,
    [string]$OutFile = ".\ServerHealth_$(Get-Date -Format yyyyMMdd_HHmm).csv"
)

$results = foreach ($server in $ComputerName) {
    try {
        $os = Get-CimInstance Win32_OperatingSystem -ComputerName $server -ErrorAction Stop
        $uptimeDays = [math]::Round(((Get-Date) - $os.LastBootUpTime).TotalDays, 1)

        $lowDisks = Get-CimInstance Win32_LogicalDisk -ComputerName $server -Filter "DriveType=3" |
            Where-Object { $_.Size -gt 0 -and ($_.FreeSpace / $_.Size * 100) -lt $DiskWarnPercent } |
            ForEach-Object { "{0} {1}% free" -f $_.DeviceID, [math]::Round($_.FreeSpace / $_.Size * 100, 1) }

        $stoppedSvcs = Get-CimInstance Win32_Service -ComputerName $server -Filter "StartMode='Auto' AND State<>'Running'" |
            Select-Object -ExpandProperty Name

        $events = Get-WinEvent -ComputerName $server -FilterHashtable @{
            LogName = 'System'; Level = 1, 2; StartTime = (Get-Date).AddHours(-$EventHours)
        } -ErrorAction SilentlyContinue

        [pscustomobject]@{
            Server          = $server
            Status          = 'Reachable'
            UptimeDays      = $uptimeDays
            LowDisks        = ($lowDisks -join '; ')
            StoppedAutoSvcs = ($stoppedSvcs -join '; ')
            CriticalErrors  = ($events | Measure-Object).Count
        }
    }
    catch {
        [pscustomobject]@{
            Server = $server; Status = "Unreachable: $($_.Exception.Message)"
            UptimeDays = $null; LowDisks = $null; StoppedAutoSvcs = $null; CriticalErrors = $null
        }
    }
}

$results | Format-Table -AutoSize
$results | Export-Csv -Path $OutFile -NoTypeInformation
Write-Host "Report saved to $OutFile"
