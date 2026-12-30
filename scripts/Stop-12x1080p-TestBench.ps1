<#
.SYNOPSIS
    Stops all FFmpeg RTSP publishers and MediaMTX started by Start-12x1080p-TestBench.ps1.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$StateFile = Join-Path $PSScriptRoot ".state\processes.json"

if (-not (Test-Path -LiteralPath $StateFile)) {
    Write-Host "No active test bench state file found."
    return
}

$State = Get-Content -LiteralPath $StateFile -Raw | ConvertFrom-Json

foreach ($procId in @($State.PublisherPids)) {
    if ($null -ne $procId) {
        $p = Get-Process -Id $procId -ErrorAction SilentlyContinue
        if ($p) {
            Stop-Process -Id $procId -Force -ErrorAction SilentlyContinue
            Write-Host "Stopped FFmpeg publisher PID $procId."
        }
    }
}

if ($State.OwnsMediaMtx -and $null -ne $State.MediaMtxPid) {
    $m = Get-Process -Id $State.MediaMtxPid -ErrorAction SilentlyContinue
    if ($m) {
        Stop-Process -Id $State.MediaMtxPid -Force -ErrorAction SilentlyContinue
        Write-Host "Stopped MediaMTX PID $($State.MediaMtxPid)."
    }
}

Remove-Item -LiteralPath $StateFile -Force -ErrorAction SilentlyContinue
Write-Host "Test bench stopped cleanly." -ForegroundColor Green
