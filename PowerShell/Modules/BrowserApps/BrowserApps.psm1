<#
.SYNOPSIS
    Lists local HTML apps and opens them in the default browser.
#>

$script:BrowserAppsPath = Join-Path $PSScriptRoot 'Apps'

. (Join-Path $PSScriptRoot 'Private\Get-BrowserAppTitle.ps1')
. (Join-Path $PSScriptRoot 'Public\Get-BrowserApp.ps1')
. (Join-Path $PSScriptRoot 'Public\Open-BrowserApp.ps1')
. (Join-Path $PSScriptRoot 'Public\Menu.ps1')

Export-ModuleMember -Function Get-BrowserApp, Open-BrowserApp, Show-BrowserAppMenu -Alias browser-app
