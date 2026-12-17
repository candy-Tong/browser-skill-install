#requires -Version 5.1
# Install one local Windows x64 release without changing PATH or starting a daemon.
[CmdletBinding()]
param(
    [ValidateSet('0.7.0', '0.6.0', '0.5.0')]
    [string]$Version = '0.7.0',
    [string]$InstallDir = $env:BSK_INSTALL_DIR
)
$ErrorActionPreference = 'Stop'
$arch = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
if ($env:OS -ne 'Windows_NT' -or $arch -ne 'AMD64') {
    throw 'This installer requires Windows x64.'
}
if (-not $InstallDir) { $InstallDir = Join-Path $HOME '.local/bin' }
$relative = "cli/$Version/bsk-v$Version-x86_64-pc-windows-msvc.zip"
$archive = Join-Path $PSScriptRoot $relative
$checksums = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'SHA256SUMS')
$entries = @($checksums | Where-Object { $_.EndsWith("  $relative") })
if ($entries.Count -ne 1 -or $entries[0] -notmatch '^[a-fA-F0-9]{64}  ') {
    throw "Missing or invalid checksum for $relative"
}
$actual = (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash
if ($actual -ne $entries[0].Substring(0, 64)) { throw "SHA-256 mismatch: $relative" }

$destination = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($InstallDir)
$target = Join-Path $destination 'bsk.exe'
$tempDir = Join-Path $destination ('.bsk-' + [Guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($tempDir)
try {
    Expand-Archive -LiteralPath $archive -DestinationPath $tempDir
    $source = Join-Path $tempDir 'bsk.exe'
    if (Test-Path -LiteralPath $target) {
        $existing = Get-Item -LiteralPath $target -Force
        if (-not $existing.PSIsContainer -and -not ($existing.Attributes -band [IO.FileAttributes]::ReparsePoint) -and
            (Get-FileHash -LiteralPath $target).Hash -eq (Get-FileHash -LiteralPath $source).Hash) {
            Write-Output "Already installed: $target ($Version)"
            return
        }
        throw "Refusing to replace $target. Specify another -InstallDir."
    }
    [IO.File]::Move($source, $target)
    Write-Output "Installed bsk $Version (windows-x64) at $target"
} finally {
    Remove-Item -LiteralPath $tempDir -Recurse -Force
}
