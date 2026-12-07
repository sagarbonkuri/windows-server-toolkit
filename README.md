# windows-server-toolkit

PowerShell scripts I use for day-to-day Windows Server and Active Directory operations.

| Script | What it does |
|---|---|
| `Get-ServerHealth.ps1` | Uptime, low disk space, stopped automatic services and recent critical System events for one or many servers, exported to CSV |
| `Get-StaleADAccounts.ps1` | Read-only report of enabled AD users and computers that have not logged on in N days |

## Usage
```powershell
.\Get-ServerHealth.ps1 -ComputerName SRV01,SRV02 -DiskWarnPercent 15
.\Get-StaleADAccounts.ps1 -DaysInactive 90
```

## Notes
- Both scripts are read-only. They report, they don't change anything.
- `Get-StaleADAccounts.ps1` needs the ActiveDirectory module (RSAT).
- Remote checks use CIM/WinRM, so the account needs rights on the target servers.
