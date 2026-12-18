<#
Install dependencies for one language in the skeleton and save the choice in
.interview-language for start-interview. Re-run before the interview to change it.
This script does not stage, commit, or push anything.
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)][string]$Language,
    [Alias('h')][switch]$Help
)
$ErrorActionPreference = 'Stop'
$Supported = 'typescript'

function Stop-WithError {
    param([string]$Message)
    [Console]::Error.WriteLine("ERROR: $Message"); exit 1
}

if ($Help) { Write-Host 'Usage: ./setup.ps1 [typescript]'; exit 0 }
if ([string]::IsNullOrEmpty($Language)) { $Language = $Supported }
if ($Language -cne $Supported) {
    Stop-WithError "Unknown language '$Language'. Supported: $Supported."
}
[Console]::Error.WriteLine('WARNING: pick your language from the list in your recruiting coordination instructions.')

$packageJson = Join-Path $PSScriptRoot 'package.json'
$lockFile = Join-Path $PSScriptRoot 'package-lock.json'
if (-not (Test-Path -LiteralPath $packageJson) -or -not (Test-Path -LiteralPath $lockFile)) {
    Stop-WithError "Missing package.json or package-lock.json in $PSScriptRoot."
}

# Prefer npm.cmd so Windows callers get a real process exit status.
$npm = Get-Command npm.cmd -ErrorAction SilentlyContinue
if (-not $npm) { $npm = Get-Command npm -ErrorAction SilentlyContinue }
if (-not $npm) { Stop-WithError 'npm was not found. Install Node.js, then rerun.' }

Write-Host "Installing typescript dependencies in $PSScriptRoot ..."
$code = 1
$previous = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
try { Push-Location -LiteralPath $PSScriptRoot; & $npm.Source ci; $code = $LASTEXITCODE }
finally { Pop-Location; $ErrorActionPreference = $previous }
if ($code -ne 0) {
    Stop-WithError "'npm ci' failed in $PSScriptRoot (exit $code). Language not saved."
}

$stateFile = Join-Path $PSScriptRoot '.interview-language'
try { [System.IO.File]::WriteAllText($stateFile, "typescript`n", (New-Object System.Text.UTF8Encoding($false))) }
catch { Stop-WithError "Could not write $stateFile." }

Write-Host 'Setup complete. Language: typescript (saved in .interview-language).'
