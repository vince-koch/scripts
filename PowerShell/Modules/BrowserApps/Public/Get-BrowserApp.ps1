function Get-BrowserApp {
    <#
    .SYNOPSIS
        Lists HTML apps bundled with the BrowserApps module.
    .DESCRIPTION
        Returns one object per .html or .htm file in the module Apps folder.
        Name is the file name without an extension. Title is read from the document.
        Add an app by dropping another HTML file into that folder.
    .PARAMETER Name
        Wildcard filter matched against the app name. The default lists every app.
    .EXAMPLE
        Get-BrowserApp
    .EXAMPLE
        Get-BrowserApp delimited-file-viewer
    #>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0)]
        [string]$Name = '*'
    )

    if (-not (Test-Path -LiteralPath $script:BrowserAppsPath -PathType Container)) {
        Write-Error "Browser apps folder was not found: $script:BrowserAppsPath"
        return
    }

    Get-ChildItem -LiteralPath $script:BrowserAppsPath -File |
        Where-Object { $_.Extension -in '.html', '.htm' } |
        Sort-Object BaseName |
        Where-Object { $_.BaseName -like $Name } |
        ForEach-Object {
            [pscustomobject]@{
                PSTypeName = 'BrowserApps.BrowserApp'
                Name       = $_.BaseName
                Title      = Get-BrowserAppTitle -Path $_.FullName -Fallback $_.BaseName
                Path       = $_.FullName
            }
        }
}
