#requires -Version 5.1
# start-interview.ps1 - redeem an interview session code and switch the clone to it.
# Usage: ./start-interview.ps1 <session code>
# Reads .interview-language (written by setup) and the endpoint from
# INTERVIEW_REDEEM_URL or the tracked interview.env. Only git and
# PowerShell are used. The redeem response carries a token, so nothing from
# the response, from git, or from exceptions is ever printed.

[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string] $Code
)

$ErrorActionPreference = 'Stop'
$Repo = $PSScriptRoot

trap {
    [Console]::Error.WriteLine("start-interview: unexpected failure.")
    exit 1
}

function Fail {
    param([Parameter(Mandatory = $true)][string] $Message)
    [Console]::Error.WriteLine("start-interview: $Message")
    exit 1
}

# Run git in the repository quietly. Output is returned, never shown.
function Invoke-Git {
    param(
        [Parameter(Mandatory = $true)][string[]] $Arguments,
        [switch] $AllowFailure
    )
    $output = & git -C $Repo @Arguments 2>$null
    if ($LASTEXITCODE -ne 0 -and -not $AllowFailure) {
        Fail "git $($Arguments[0]) failed."
    }
    return ((@($output) -join "`n").Trim())
}

function Get-Config {
    param([Parameter(Mandatory = $true)][string] $Key)
    $value = Invoke-Git -Arguments @('config', '--local', '--get', $Key) -AllowFailure
    if ([string]::IsNullOrEmpty($value)) { return $null }
    return $value
}

# HTTPS, or HTTP only for a loopback host (local testing).
function Test-RemoteUrl {
    param([string] $Url)
    if ([string]::IsNullOrWhiteSpace($Url) -or $Url -match '\s') { return $false }
    $parsed = $null
    if (-not [System.Uri]::TryCreate($Url, [System.UriKind]::Absolute, [ref]$parsed)) { return $false }
    if ($parsed.Scheme -eq 'https') { return $true }
    if ($parsed.Scheme -eq 'http') { return $parsed.IsLoopback }
    return $false
}

if ([string]::IsNullOrWhiteSpace($Code) -or $Code -notmatch '^[A-Za-z0-9_-]{1,128}$') {
    Fail "usage: ./start-interview.ps1 <session code> (letters, digits, underscore, dash)"
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Fail "git is required but was not found on PATH." }

# The challenge lives on main and the candidate never changes branches.
$branch = Invoke-Git -Arguments @('rev-parse', '--abbrev-ref', 'HEAD') -AllowFailure
if ($branch -ne 'main') { Fail "the repository must be on branch 'main'." }

# Compare raw origin strings so a url.insteadOf rewrite cannot affect the
# decision, including when start-interview is run again on a session origin.
$origin = Get-Config -Key 'remote.origin.url'
if ([string]::IsNullOrEmpty($origin)) { Fail "no origin remote is configured." }
$skeleton = Get-Config -Key 'interview.skeletonRemote'
if ([string]::IsNullOrEmpty($skeleton)) {
    Invoke-Git -Arguments @('config', '--local', 'interview.skeletonRemote', $origin) | Out-Null
    $skeleton = $origin
}

# The language was chosen before the interview and saved by the setup script.
$languagePath = Join-Path $Repo '.interview-language'
if (-not (Test-Path -LiteralPath $languagePath -PathType Leaf)) {
    Fail "no saved language selection. Run the setup script first."
}
$language = (Get-Content -LiteralPath $languagePath -Raw).Trim()
if ($language -cne 'typescript') { Fail "the saved language is not supported." }

# Still on the public skeleton clone: refresh main and discard tracked changes,
# keeping ignored files. Doing this first means the latest tracked endpoint is
# used below. On retry the session origin is kept and no work is discarded.
$onPublic = ($origin -ceq $skeleton)
if ($onPublic) {
    Write-Host "Updating to the latest public main..."
    Invoke-Git -Arguments @('fetch', '--no-tags', 'origin', 'refs/heads/main') | Out-Null
    Invoke-Git -Arguments @('reset', '--hard', 'FETCH_HEAD') | Out-Null
    Invoke-Git -Arguments @('clean', '-fd') | Out-Null
}

$endpoint = $env:INTERVIEW_REDEEM_URL
if ([string]::IsNullOrWhiteSpace($endpoint)) {
    $endpointPath = Join-Path $Repo 'interview.env'
    if (Test-Path -LiteralPath $endpointPath -PathType Leaf) {
        foreach ($line in (Get-Content -LiteralPath $endpointPath)) {
            if ($line.StartsWith('INTERVIEW_REDEEM_URL=', [StringComparison]::Ordinal)) {
                $endpoint = $line.Substring('INTERVIEW_REDEEM_URL='.Length)
                break
            }
        }
    }
}
$endpoint = ([string]$endpoint).Trim()
if (-not (Test-RemoteUrl $endpoint)) {
    Fail "the redeem endpoint must use HTTPS (HTTP is allowed only for loopback)."
}

# One request; the code authenticates it.
Write-Host "Redeeming the session code..."
$body = @{ code = $Code; language = $language } | ConvertTo-Json -Compress
$request = @{
    Method = 'Post'
    Uri = $endpoint
    Body = $body
    ContentType = 'application/json'
    MaximumRedirection = 0
    TimeoutSec = 120
    ErrorAction = 'Stop'
}
if ($PSVersionTable.PSVersion.Major -lt 6) { $request['UseBasicParsing'] = $true }
try {
    $remote = Invoke-RestMethod @request
}
catch {
    $status = 0
    if ($null -ne $_.Exception.Response) { $status = [int]$_.Exception.Response.StatusCode }
    if ($status -eq 409 -or $status -eq 422) {
        Fail "the session could not be opened for this language. Check with your interviewer."
    }
    Fail "could not redeem the code. Check it with your interviewer and try again."
}

$remote = ("$remote").Trim()
if (-not (Test-RemoteUrl $remote)) {
    Fail "the redeem endpoint returned an unexpected remote."
}

Write-Host "Switching to the session remote..."
Invoke-Git -Arguments @('remote', 'set-url', 'origin', $remote) | Out-Null

# Pull by remote name: passing the authenticated URL would write the token to
# the reflog. A failed pull leaves the session origin in place, so a retry does
# not reset the candidate's work.
Write-Host "Pulling the challenge..."
Invoke-Git -Arguments @('pull', '--ff-only', '--no-tags', 'origin', 'main') | Out-Null

Write-Host "Challenge ready. Open challenges/$language/ for instructions."
Write-Host "Commit and push your solution to main when finished."
exit 0
