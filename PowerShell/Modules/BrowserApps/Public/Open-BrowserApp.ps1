function Open-BrowserApp {
    <#
    .SYNOPSIS
        Opens a local HTML app in the default browser.
    .DESCRIPTION
        Resolves an app by the name returned from Get-BrowserApp and opens that
        HTML file with the program associated with it, which is the default browser.
    .PARAMETER Name
        App name, such as jsonl-editor. Tab completion lists the bundled apps.
        Pipeline input from Get-BrowserApp is accepted.
    .EXAMPLE
        Open-BrowserApp jsonl-editor
    .EXAMPLE
        Get-BrowserApp -Name delimited-file-viewer | Open-BrowserApp
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ArgumentCompleter({
            param($commandName, $parameterName, $wordToComplete, $commandAst, $fakeBoundParameters)

            $pattern = "$([WildcardPattern]::Escape($wordToComplete))*"
            foreach ($app in Get-BrowserApp) {
                if ($app.Name -notlike $pattern) { continue }

                $text = $app.Name
                if ($text.IndexOf(' ') -ge 0 -or $text.IndexOf("'") -ge 0) {
                    $text = "'" + $text.Replace("'", "''") + "'"
                }

                [System.Management.Automation.CompletionResult]::new(
                    $text,
                    $app.Name,
                    [System.Management.Automation.CompletionResultType]::ParameterValue,
                    $app.Title)
            }
        })]
        [string[]]$Name
    )

    begin {
        $apps = @{}
        foreach ($app in Get-BrowserApp) {
            $apps[$app.Name] = $app
        }
    }

    process {
        foreach ($appName in $Name) {
            $app = $apps[$appName]
            if (-not $app) {
                $available = if ($apps.Count) { ($apps.Keys | Sort-Object) -join ', ' } else { '(none)' }
                Write-Error -Message "Browser app '$appName' was not found. Available apps: $available" -Category ObjectNotFound -ErrorId BrowserAppNotFound -TargetObject $appName
                continue
            }

            if ($PSCmdlet.ShouldProcess($app.Path, "Open '$($app.Name)' in the default browser")) {
                Invoke-Item -LiteralPath $app.Path
            }
        }
    }
}
