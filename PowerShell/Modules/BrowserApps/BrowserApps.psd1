@{
    RootModule        = 'BrowserApps.psm1'
    ModuleVersion     = '1.0.0'
    PowerShellVersion = '5.1'
    Description       = 'Lists local HTML apps and opens them in the default browser.'
    FunctionsToExport = @('Get-BrowserApp', 'Open-BrowserApp', 'Show-BrowserAppMenu')
    AliasesToExport   = @('browser-app')
    CmdletsToExport   = @()
    VariablesToExport = @()
}
