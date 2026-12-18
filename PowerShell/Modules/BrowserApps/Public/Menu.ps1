function Show-BrowserAppMenu {
    <#
    .SYNOPSIS
        Opens a menu for choosing an HTML app to launch in the default browser.
    .EXAMPLE
        browser-app
    #>
    [CmdletBinding()]
    param()

    Import-Module PwshSpectreConsole -ErrorAction Stop

    while ($true) {
        $apps = @(Get-BrowserApp)
        if ($apps.Count -eq 0) {
            Write-Warning 'No browser apps were found.'
            return
        }

        $width = ($apps | ForEach-Object { $_.Name.Length } | Measure-Object -Maximum).Maximum
        $choices = @(
            foreach ($app in $apps) {
                [pscustomobject]@{
                    Name  = $app.Name
                    Label = '{0}  {1}' -f $app.Name.PadRight($width), $app.Title
                }
            }
            [pscustomobject]@{ Name = 'Exit'; Label = 'Exit' }
        )

        $action = Read-SpectreSelection `
            -Message 'Browser apps' `
            -Choices $choices `
            -ChoiceLabelProperty { $_.Label } `
            -EnableSearch `
            -Color 'Cyan1'

        if (-not $action -or $action.Name -eq 'Exit') {
            return
        }

        Open-BrowserApp -Name $action.Name
    }
}

Set-Alias -Name browser-app -Value Show-BrowserAppMenu
