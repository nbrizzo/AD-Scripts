<#
.SYNOPSIS
Active Directory Overview
Created by Nick Brizzolara
Created on 04/23/2025

.DESCRIPTION
Used to pull a full report of AD health and objects.

#>

#Check if C:\ADHealthOverview exists, if not create it.
#Required for CSV outputs
$PathExists = Test-Path -Path "C:\ADHealthOverview" -ErrorAction SilentlyContinue
if ($PathExists -eq $false) {
    New-Item -Path "C:\" -Name "AdHealthOverview" -ItemType Directory
    Write-Host "Created C:\ADHealthOverview directory."
} else {
    Write-Host "C:\ADHealthOverview directory already exists."
}

#Exports CSV's of all built-in privelleged groups from Active Directory
$DomainAdmins = Get-AdGroup -Identity "Domain Admins" | Get-AdGroupMember
if ($domainadmins.count -eq 0) {
    Write-Host "No members found in Domain Admins group."
} else {
    Write-Host "$($domainadmins.count) members found in Domain Admins group."
    $DomainAdmins | Export-CSV -path "C:\ADHealthOverview\DomainAdmins.CSV"
}

$EnterpriseAdmins = Get-AdGroup -Identity "Enterprise Admins" | Get-AdGroupMember
if ($enterpriseadmins.count -eq 0) {
    Write-Host "No members found in Enterprise Admins group."
} else {
    Write-Host "$($enterpriseadmins.count) members found in Enterprise Admins group."
    $EnterpriseAdmins | Export-CSV -Path "C:\ADHealthOverview\EnterpriseAdmins.CSV"
}

$SchemaAdmins = Get-ADGroup -Identity "Schema Admins" | Get-AdGroupMember
if ($schemaadmins.count -eq 0) {
    Write-Host "No members found in Schema Admins group."
} else {
    Write-Host "$($schemaadmins.count) members found in Schema Admins group."
    $SchemaAdmins | Export-CSV -Path "C:\ADHealthOverview\SchemaAdmins.CSV"
}

$Administrators = Get-AdGroup -Identity "Administrators" | Get-AdGroupMember
if ($administrators.count -eq 0) {
    Write-Host "No members found in Administrators group."
} else {
    Write-Host "$($administrators.count) members found in Administrators group."
    $Administrators | Export-CSV -Path "C:\ADHealthOverview\Administrators.CSV"
}

$BackupOperators = Get-AdGroup -Identity "Backup Operators" | Get-AdGroupMember
if ($backupoperators.count -eq 0) {
    Write-Host "No members found in Backup Operators group."
} else {
    Write-Host "$($backupoperators.count) members found in Backup Operators group."
    $BackupOperators | Export-CSV -Path "C:\ADHealthOverview\BackupOperators.CSV"
}

$AccountOperators = Get-AdGroup -Identity "Account Operators" | Get-AdGroupMember
if ($accountoperators.count -eq 0) {
    Write-Host "No members found in Account Operators group."
} else {
    Write-Host "$($accountoperators.count) members found in Account Operators group."
    $AccountOperators | Export-CSV -Path "C:\ADHealthOverview\AccountOperators.CSV"
}

$ServerOperators = Get-AdGroup -Identity "Server Operators" | Get-AdGroupMember
if ($serveroperators.count -eq 0) {
    Write-Host "No members found in Server Operators group."
} else {
    Write-Host "$($serveroperators.count) members found in Server Operators group."
    $ServerOperators | Export-CSV -Path "C:\ADHealthOverview\ServerOperators.CSV"
}

#Basic AD Information
Get-AdDomain | Select-Object Name, Forest, DomainMode, PDCEmulator, RIDMaster, InfrastructureMaster | Export-CSV -Path "C:\ADHealthOverview\ADDomainInfo.csv"
Get-AdForest | Select-Object Name, ForestMode, RootDomain, GlobalCatalogs, DomainNamingMaster, SchemaMaster | Export-CSV -Path "C:\ADHealthOverview\ADForestInfo.csv"
netdom query fsmo > "C:\ADHealthOverview\FSMOHolders.txt"

#Check AD Repliciation Health
Repadmin -Replsum > C:\ADHealthOverview\Replsum.txt
DCDiag /v > C:\ADHealthOverview\DCDiag.txt

#Check AD Sites and Services
Get-ADReplicationSite -Filter * | Select-Object Name, InterSiteTopologyGenerator | Export-CSV -Path "C:\ADHealthOverview\ADReplicationSites.csv"
Get-ADReplicationSubnet -Filter * | Select-Object Name, Site | Export-CSV -Path "C:\ADHealthOverview\ADReplicationSubnets.csv"

#Check AD Group Policy
Get-GPO -All | Select-Object DisplayName, Id, GpoStatus | Export-CSV -Path "C:\ADHealthOverview\GPOs.csv"

#DHCP Check
Get-DhcpServerv4Scope | Select-Object ScopeId, SubnetMask, StartRange, EndRange ,LeaseDuration, State | Export-CSV -Path "C:\ADHealthOverview\DHCPScopes.csv"