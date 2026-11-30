function Clear-DotNetArtifacts {
    <#
    .SYNOPSIS
        Removes build artifacts from .NET solutions and projects.
    .DESCRIPTION
        Removes .vs, .vscode, and build directories beside solutions; bin and
        obj directories beside projects; and orphan folders containing only bin
        and obj. Use -DryRun to report targets without removing them.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [switch]$DryRun,

        [Parameter(Position = 0)]
        [string]$Path = (Get-Location).Path
    )

    $rootPath = (Resolve-Path -LiteralPath $Path -ErrorAction Stop).Path
    $targets = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    $skip = [System.Collections.Generic.HashSet[string]]::new([string[]]('bin', 'obj', '.git', 'node_modules'), [System.StringComparer]::OrdinalIgnoreCase)
    $pending = [System.Collections.Generic.Stack[System.IO.DirectoryInfo]]::new()
    $pending.Push([System.IO.DirectoryInfo]::new($rootPath))

    # Single pass, one listing per directory, pruning directories that never contain projects.
    while ($pending.Count -gt 0) {
        $dir = $pending.Pop()
        $subDirs = [System.Collections.Generic.List[string]]::new()
        $hasFiles = $false
        $hasProject = $false
        $hasSolution = $false
        try {
            foreach ($entry in $dir.EnumerateFileSystemInfos()) {
                if ($entry -is [System.IO.DirectoryInfo]) {
                    $subDirs.Add($entry.Name)
                    if (-not ($entry.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -and -not $skip.Contains($entry.Name)) {
                        $pending.Push($entry)
                    }
                }
                else {
                    $hasFiles = $true
                    if ($entry.Extension -eq '.csproj') { $hasProject = $true }
                    elseif ($entry.Extension -in '.sln', '.slnx') { $hasSolution = $true }
                }
            }
        }
        catch { continue }

        if ($hasSolution) {
            foreach ($name in '.vs', '.vscode', 'build') {
                if ($subDirs -contains $name) { [void]$targets.Add((Join-Path $dir.FullName $name)) }
            }
        }
        if ($hasProject) {
            foreach ($name in 'bin', 'obj') {
                if ($subDirs -contains $name) { [void]$targets.Add((Join-Path $dir.FullName $name)) }
            }
        }
        if (-not $hasFiles -and $subDirs.Count -eq 2 -and
            -not ($dir.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -and
            $subDirs -contains 'bin' -and $subDirs -contains 'obj') {
            [void]$targets.Add($dir.FullName)
        }
    }
    if ($targets.Count -eq 0) {
        Write-Host 'No .NET build artifacts found.' -ForegroundColor DarkGray
        return
    }

    foreach ($target in $targets | Sort-Object { $_.Length } -Descending) {
        if ($DryRun) {
            Write-Host "[DRY RUN] Would remove: $target" -ForegroundColor Yellow
        }
        elseif ($PSCmdlet.ShouldProcess($target, 'Remove .NET build artifacts')) {
            Remove-Item -LiteralPath $target -Recurse -Force -ErrorAction Stop
            Write-Host "Removed: $target" -ForegroundColor Green
        }
    }
}
