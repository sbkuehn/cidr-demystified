<#
.SYNOPSIS
Allowlist your current public IPv4 address on an Azure Storage Account firewall.

.AUTHOR
Shannon Eldridge-Kuehn c. 2026

.PARAMETER ResourceGroup
Resource group name.

.PARAMETER StorageAccountName
Storage account name.

.PARAMETER WhatIf
Shows what would happen if the command runs. No changes are made.

.EXAMPLE
./Azure-Storage-AllowMyIp.ps1 -ResourceGroup myRg -StorageAccountName mystorageacct

.NOTES
Uses Az.Storage cmdlets (no Azure CLI).
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$ResourceGroup,

    [Parameter(Mandatory=$true)]
    [string]$StorageAccountName,

    [switch]$WhatIf
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

. "$PSScriptRoot/_Common.ps1"
Assert-AzPowerShellReady

# Azure Storage rejects /31 and /32 ranges, so pass the plain IP address
$ip = Get-PublicIpv4

Write-Host "About to allowlist $ip on Storage Account: $StorageAccountName (RG: $ResourceGroup)"

if ($WhatIf) {
    Write-Host "WhatIf: Add-AzStorageAccountNetworkRule -ResourceGroupName $ResourceGroup -Name $StorageAccountName -IPAddressOrRange $ip"
    return
}

$null = Add-AzStorageAccountNetworkRule -ResourceGroupName $ResourceGroup -Name $StorageAccountName -IPAddressOrRange $ip

Write-Host "Done."
