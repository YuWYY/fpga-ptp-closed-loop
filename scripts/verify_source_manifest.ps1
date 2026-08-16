[CmdletBinding()]
param(
    [string]$RepositoryRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
$root = [System.IO.Path]::GetFullPath($RepositoryRoot)
$manifest = Join-Path $root 'SOURCE_MANIFEST.sha256'

if (-not (Test-Path -LiteralPath $manifest)) {
    throw "Manifest not found: $manifest"
}

$checked = 0
$failures = [System.Collections.Generic.List[string]]::new()

foreach ($line in Get-Content -LiteralPath $manifest) {
    if ([string]::IsNullOrWhiteSpace($line)) {
        continue
    }
    if ($line -notmatch '^([0-9a-fA-F]{64})  (.+)$') {
        $failures.Add("Malformed manifest line: $line")
        continue
    }

    $expected = $Matches[1].ToLowerInvariant()
    $relative = $Matches[2].Replace('/', [System.IO.Path]::DirectorySeparatorChar)
    $path = [System.IO.Path]::GetFullPath((Join-Path $root $relative))
    if (-not $path.StartsWith($root + [System.IO.Path]::DirectorySeparatorChar, [System.StringComparison]::OrdinalIgnoreCase)) {
        $failures.Add("Path escapes repository root: $relative")
        continue
    }
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        $failures.Add("Missing file: $relative")
        continue
    }

    $actual = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actual -ne $expected) {
        $failures.Add("Hash mismatch: $relative")
    }
    $checked++
}

if ($failures.Count -ne 0) {
    $failures | ForEach-Object { Write-Error $_ }
    throw "Source manifest verification failed with $($failures.Count) error(s)."
}

Write-Host "Source manifest verified: $checked files."

