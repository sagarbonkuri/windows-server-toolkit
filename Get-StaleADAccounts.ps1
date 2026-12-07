<#
.SYNOPSIS
  Reports enabled AD user and computer accounts that have not logged on recently.
.DESCRIPTION
  Read-only report. Nothing is disabled or deleted. Use the CSV to review
  stale accounts with the owner before any cleanup.
  Requires the ActiveDirectory module (RSAT).
.EXAMPLE
  .\Get-StaleADAccounts.ps1 -DaysInactive 90
#>
param(
    [int]$DaysInactive = 90,
    [string]$OutFile = ".\StaleADAccounts_$(Get-Date -Format yyyyMMdd).csv"
)

Import-Module ActiveDirectory -ErrorAction Stop
$cutoff = (Get-Date).AddDays(-$DaysInactive)

$users = Get-ADUser -Filter { Enabled -eq $true -and LastLogonDate -lt $cutoff } `
    -Properties LastLogonDate, PasswordLastSet, Description |
    Select-Object @{n='Type';e={'User'}}, Name, SamAccountName, LastLogonDate, PasswordLastSet, Description

$computers = Get-ADComputer -Filter { Enabled -eq $true -and LastLogonDate -lt $cutoff } `
    -Properties LastLogonDate, OperatingSystem, Description |
    Select-Object @{n='Type';e={'Computer'}}, Name, @{n='SamAccountName';e={$_.SamAccountName}},
        LastLogonDate, @{n='PasswordLastSet';e={$null}}, @{n='Description';e={$_.OperatingSystem}}

$report = @($users) + @($computers) | Sort-Object Type, LastLogonDate
$report | Export-Csv -Path $OutFile -NoTypeInformation

Write-Host ("Stale users: {0}  Stale computers: {1}  (inactive > {2} days)" -f `
    @($users).Count, @($computers).Count, $DaysInactive)
Write-Host "Report saved to $OutFile"
