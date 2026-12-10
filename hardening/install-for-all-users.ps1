<#
.SYNOPSIS
  Installs ElderSafety for every Windows user and every profile of Chrome and Edge on this PC.

.DESCRIPTION
  Writes the browsers' "force-install" machine policy (ExtensionInstallForcelist) under
  HKEY_LOCAL_MACHINE. Chrome and Edge then install ElderSafety in every profile, keep it updated
  from the store, and hide the Remove button.

  ElderSafety must be published in the Chrome Web Store and/or Edge Add-ons first (an unlisted or
  hidden listing is fine). On a home PC, the browsers ignore this policy for extensions that are
  not in a store - a "Load unpacked" folder or a self-hosted file will not work.

  Run from an administrator PowerShell. Nothing is sent anywhere; it only changes the registry.

.PARAMETER ChromeId
  The 32-letter ElderSafety ID from the Chrome Web Store.

.PARAMETER EdgeId
  The ElderSafety ID from Edge Add-ons. If you leave it out but give -ChromeId, Edge installs the
  Chrome Web Store version instead (Edge supports that).

.PARAMETER ConfigUrl
  Optional. Your family config URL (for example the raw link of your secret Gist). It is set as a
  managed policy, so it can't be changed on the setup page.

.PARAMETER Remove
  Undo: removes the entries this script adds for the given IDs.

.EXAMPLE
  .\install-for-all-users.ps1 -ChromeId abcdefghijklmnopabcdefghijklmnop

.EXAMPLE
  .\install-for-all-users.ps1 -ChromeId <id> -EdgeId <id> -ConfigUrl https://gist.githubusercontent.com/...

.EXAMPLE
  .\install-for-all-users.ps1 -ChromeId <id> -EdgeId <id> -Remove
#>
[CmdletBinding()]
param(
  [string]$ChromeId,
  [string]$EdgeId,
  [string]$ConfigUrl,
  [switch]$Remove
)

$ErrorActionPreference = 'Stop'

$ChromeUpdateUrl = 'https://clients2.google.com/service/update2/crx'
$EdgeUpdateUrl   = 'https://edge.microsoft.com/extensionwebstorebase/v1/crx'
$ChromeRoot = 'HKLM:\SOFTWARE\Policies\Google\Chrome'
$EdgeRoot   = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'

function Test-IsAdmin {
  $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
  $principal = New-Object Security.Principal.WindowsPrincipal($identity)
  return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Assert-ExtensionId([string]$Id, [string]$Label) {
  if ($Id -notmatch '^[a-p]{32}$') {
    throw "$Label '$Id' doesn't look like an extension ID (32 letters from a to p). Copy it from the store page address or from chrome://extensions / edge://extensions."
  }
}

function Get-ForcelistEntries([string]$Root) {
  $key = Join-Path $Root 'ExtensionInstallForcelist'
  if (-not (Test-Path $key)) { return @() }
  $item = Get-Item $key
  foreach ($name in $item.GetValueNames()) {
    [pscustomobject]@{ Key = $key; Name = $name; Value = [string]$item.GetValue($name) }
  }
}

function Add-Forcelist([string]$Root, [string]$Id, [string]$UpdateUrl, [string]$Browser) {
  $key = Join-Path $Root 'ExtensionInstallForcelist'
  $entry = "$Id;$UpdateUrl"
  $existing = @(Get-ForcelistEntries $Root)
  $mine = $existing | Where-Object { $_.Value -like "$Id;*" -or $_.Value -eq $Id }
  if ($mine) {
    foreach ($m in $mine) {
      if ($m.Value -ne $entry) {
        Set-ItemProperty -Path $key -Name $m.Name -Value $entry
        Write-Host "  ${Browser}: updated force-install entry $($m.Name) -> $entry"
      } else {
        Write-Host "  ${Browser}: already set (entry $($m.Name))"
      }
    }
    return
  }
  if (-not (Test-Path $key)) { New-Item -Path $key -Force | Out-Null }
  $used = @($existing | ForEach-Object { $_.Name })
  $n = 1
  while ($used -contains [string]$n) { $n++ }
  New-ItemProperty -Path $key -Name ([string]$n) -Value $entry -PropertyType String -Force | Out-Null
  Write-Host "  ${Browser}: added force-install entry $n -> $entry"
}

function Remove-Forcelist([string]$Root, [string]$Id, [string]$Browser) {
  $found = $false
  foreach ($e in @(Get-ForcelistEntries $Root)) {
    if ($e.Value -like "$Id;*" -or $e.Value -eq $Id) {
      Remove-ItemProperty -Path $e.Key -Name $e.Name
      Write-Host "  ${Browser}: removed force-install entry $($e.Name)"
      $found = $true
    }
  }
  if (-not $found) { Write-Host "  ${Browser}: no force-install entry for $Id" }
}

function Set-ManagedConfigUrl([string]$Root, [string]$Id, [string]$Url, [string]$Browser) {
  $key = Join-Path $Root "3rdparty\extensions\$Id\policy"
  if (-not (Test-Path $key)) { New-Item -Path $key -Force | Out-Null }
  New-ItemProperty -Path $key -Name 'configUrl' -Value $Url -PropertyType String -Force | Out-Null
  Write-Host "  ${Browser}: family config URL set"
}

function Remove-ManagedConfig([string]$Root, [string]$Id, [string]$Browser) {
  $key = Join-Path $Root "3rdparty\extensions\$Id"
  if (Test-Path $key) {
    Remove-Item -Path $key -Recurse -Force
    Write-Host "  ${Browser}: family config URL policy removed"
  }
}

# ---- checks ----
if (-not (Test-IsAdmin)) {
  Write-Host 'Please run this from an administrator PowerShell:' -ForegroundColor Yellow
  Write-Host '  Start menu -> type "PowerShell" -> right-click -> Run as administrator.'
  exit 1
}
if (-not $ChromeId -and -not $EdgeId) {
  Write-Host 'Give at least one store ID, for example:' -ForegroundColor Yellow
  Write-Host '  .\install-for-all-users.ps1 -ChromeId <32-letter id> -EdgeId <32-letter id>'
  Write-Host 'See docs/publishing.md for where to find the IDs.'
  exit 1
}
if ($ChromeId) { $ChromeId = $ChromeId.Trim().ToLower(); Assert-ExtensionId $ChromeId 'Chrome ID' }
if ($EdgeId)   { $EdgeId   = $EdgeId.Trim().ToLower();   Assert-ExtensionId $EdgeId 'Edge ID' }
if ($ConfigUrl -and $ConfigUrl -notmatch '^https://') {
  throw 'The config URL must start with https://'
}

# Edge can install the Chrome Web Store version when there is no Edge Add-ons listing.
if ($EdgeId) {
  $edgeTargetId = $EdgeId; $edgeTargetUrl = $EdgeUpdateUrl
} else {
  $edgeTargetId = $ChromeId; $edgeTargetUrl = $ChromeUpdateUrl
}

if ($Remove) {
  Write-Host 'Removing ElderSafety machine policies...'
  if ($ChromeId) {
    Remove-Forcelist $ChromeRoot $ChromeId 'Chrome'
    Remove-ManagedConfig $ChromeRoot $ChromeId 'Chrome'
  }
  Remove-Forcelist $EdgeRoot $edgeTargetId 'Edge'
  Remove-ManagedConfig $EdgeRoot $edgeTargetId 'Edge'
  Write-Host ''
  Write-Host 'Done. Restart Chrome and Edge. The extension stays installed until removed by hand at'
  Write-Host 'chrome://extensions or edge://extensions in each profile.'
  exit 0
}

Write-Host 'Installing ElderSafety for every user and profile...'
if ($ChromeId) {
  Add-Forcelist $ChromeRoot $ChromeId $ChromeUpdateUrl 'Chrome'
  if ($ConfigUrl) { Set-ManagedConfigUrl $ChromeRoot $ChromeId $ConfigUrl 'Chrome' }
}
Add-Forcelist $EdgeRoot $edgeTargetId $edgeTargetUrl 'Edge'
if ($ConfigUrl) { Set-ManagedConfigUrl $EdgeRoot $edgeTargetId $ConfigUrl 'Edge' }

Write-Host ''
Write-Host 'Done. Next:' -ForegroundColor Green
Write-Host '  1. Remove any "Load unpacked" copy of ElderSafety first, so there are not two.'
Write-Host '  2. Open chrome://policy and edge://policy, click "Reload policies".'
Write-Host '     ExtensionInstallForcelist should show Status OK.'
Write-Host '  3. Restart the browsers. ElderSafety appears within a minute in every profile,'
Write-Host '     for every Windows user, and the setup page opens in each new profile.'
