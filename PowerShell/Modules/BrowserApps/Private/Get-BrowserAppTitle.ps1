function Get-BrowserAppTitle {
    param(
        [Parameter(Mandatory)]
        [string]$Path,

        [Parameter(Mandatory)]
        [string]$Fallback
    )

    try {
        $head = @(Get-Content -LiteralPath $Path -TotalCount 40 -ErrorAction Stop) -join "`n"
        if ($head -match '(?is)<title>\s*(.*?)\s*</title>') {
            $title = ($Matches[1] -replace '\s+', ' ').Trim()
            if ($title) { return $title }
        }
    }
    catch {
        Write-Warning "Unable to read a title from '$Path': $($_.Exception.Message)"
    }

    return $Fallback
}
