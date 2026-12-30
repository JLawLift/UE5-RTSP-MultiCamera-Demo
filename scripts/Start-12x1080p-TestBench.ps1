<#
.SYNOPSIS
    Starts 12 concurrent 1080p30 local RTSP streams via MediaMTX + FFmpeg for UE5 benchmarking.

.DESCRIPTION
    Supports two modes:
    1. Synthetic test pattern mode (default): generates 12 lightweight 1920x1080 @ 30 FPS
       labeled H.264 streams using FFmpeg's `testsrc2` source (no external video files needed).
    2. Local MP4 loop mode: pass `-MediaDir` pointing to a folder containing `camera01.mp4` ..
       `camera12.mp4` (or any 12 MP4 files) to stream them via `-c copy` with near-zero CPU usage.

.EXAMPLE
    .\Start-12x1080p-TestBench.ps1
    .\Start-12x1080p-TestBench.ps1 -StreamCount 12 -MediaDir "C:\Videos\Cameras" -RtspPort 8554
#>
[CmdletBinding()]
param(
    [int]$StreamCount = 12,
    [int]$RtspPort = 8554,
    [string]$MediaDir = "",
    [string]$MediaMtxPath = "",
    [string]$FfmpegPath = "",
    [switch]$WithAudio
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

if ($StreamCount -lt 1 -or $StreamCount -gt 64) {
    throw "StreamCount must be between 1 and 64."
}

$ScriptRoot = $PSScriptRoot
$StateDir = Join-Path $ScriptRoot ".state"
$LogDir = Join-Path $StateDir "logs"
$StateFile = Join-Path $StateDir "processes.json"
New-Item -ItemType Directory -Path $LogDir -Force | Out-Null

if (Test-Path -LiteralPath $StateFile) {
    Write-Host "Stopping existing test bench processes first..."
    & (Join-Path $ScriptRoot "Stop-12x1080p-TestBench.ps1")
}

# Locate ffmpeg.exe
if (-not $FfmpegPath) {
    $cmd = Get-Command ffmpeg.exe -ErrorAction SilentlyContinue
    if ($cmd) { $FfmpegPath = $cmd.Source }
}
if (-not $FfmpegPath -or -not (Test-Path -LiteralPath $FfmpegPath)) {
    throw "ffmpeg.exe not found on PATH. Install FFmpeg (e.g. 'winget install Gyan.FFmpeg') or pass -FfmpegPath."
}

# Locate mediamtx.exe
if (-not $MediaMtxPath) {
    $local = Join-Path $ScriptRoot "mediamtx.exe"
    if (Test-Path -LiteralPath $local) {
        $MediaMtxPath = $local
    } else {
        $cmd = Get-Command mediamtx.exe -ErrorAction SilentlyContinue
        if ($cmd) { $MediaMtxPath = $cmd.Source }
    }
}
if (-not $MediaMtxPath -or -not (Test-Path -LiteralPath $MediaMtxPath)) {
    throw "mediamtx.exe not found. Download MediaMTX from https://github.com/bluenviron/mediamtx/releases, place it next to this script (or on PATH), or pass -MediaMtxPath."
}

# Check optional MP4 folder
$MediaFiles = @()
if ($MediaDir) {
    if (-not (Test-Path -LiteralPath $MediaDir)) {
        throw "MediaDir not found: $MediaDir"
    }
    $MediaFiles = @(Get-ChildItem -LiteralPath $MediaDir -Filter "*.mp4" -File | Sort-Object Name)
    if ($MediaFiles.Count -eq 0) {
        throw "No .mp4 files found in $MediaDir"
    }
    Write-Host "Using MP4 loop mode ($($MediaFiles.Count) file(s) found in $MediaDir)." -ForegroundColor Cyan
} else {
    Write-Host "Using synthetic 1080p30 testsrc2 mode (pass -MediaDir to loop local MP4 clips with zero encode load)." -ForegroundColor Cyan
}

$ConfigPath = Join-Path $ScriptRoot "mediamtx.yml"
$OwnsMediaMtx = $false
$MediaMtxProc = $null
$Publishers = New-Object System.Collections.Generic.List[System.Diagnostics.Process]

try {
    $PortBusy = Test-NetConnection -ComputerName "127.0.0.1" -Port $RtspPort -InformationLevel Quiet -WarningAction SilentlyContinue
    if (-not $PortBusy) {
        Write-Host "Starting MediaMTX on 127.0.0.1:$RtspPort..."
        $mtxArgs = if (Test-Path -LiteralPath $ConfigPath) { "`"$ConfigPath`"" } else { "" }
        $MediaMtxProc = Start-Process -FilePath $MediaMtxPath `
            -ArgumentList $mtxArgs `
            -WorkingDirectory (Split-Path -Parent $MediaMtxPath) `
            -WindowStyle Hidden -PassThru `
            -RedirectStandardOutput (Join-Path $LogDir "mediamtx.stdout.log") `
            -RedirectStandardError (Join-Path $LogDir "mediamtx.stderr.log")
        $OwnsMediaMtx = $true
        Start-Sleep -Seconds 2
        if ($MediaMtxProc.HasExited) {
            throw "MediaMTX exited immediately. Check $LogDir\mediamtx.stderr.log"
        }
    } else {
        Write-Host "Port $RtspPort is already listening; reusing existing RTSP server." -ForegroundColor Yellow
    }

    $StreamUrls = @()
    for ($i = 1; $i -le $StreamCount; $i++) {
        $id = "camera{0:D2}" -f $i
        $url = "rtsp://127.0.0.1:$RtspPort/multiview/$id"
        $StreamUrls += $url
        $stdout = Join-Path $LogDir "$id.stdout.log"
        $stderr = Join-Path $LogDir "$id.stderr.log"

        if ($MediaFiles.Count -gt 0) {
            $mp4 = $MediaFiles[($i - 1) % $MediaFiles.Count].FullName
            $audioOpt = if ($WithAudio) { "-c:a copy" } else { "-an" }
            $ffArgs = '-nostdin -hide_banner -loglevel warning -re -stream_loop -1 -i "{0}" -map 0:v:0 {1} -c:v copy -f rtsp -rtsp_transport tcp "{2}"' -f $mp4, $audioOpt, $url
        } else {
            $audioIn = if ($WithAudio) { "-f lavfi -i sine=frequency=$($i * 80 + 220):sample_rate=48000" } else { "" }
            $audioOut = if ($WithAudio) { "-c:a aac -b:a 64k -shortest" } else { "-an" }
            $ffArgs = '-nostdin -hide_banner -loglevel warning -re -f lavfi -i "testsrc2=size=1920x1080:rate=30" {0} -c:v libx264 -preset ultrafast -tune zerolatency -g 30 -b:v 2500k -pix_fmt yuv420p {1} -f rtsp -rtsp_transport tcp "{2}"' -f $audioIn, $audioOut, $url
        }

        $p = Start-Process -FilePath $FfmpegPath -ArgumentList $ffArgs -WindowStyle Hidden -PassThru `
            -RedirectStandardOutput $stdout -RedirectStandardError $stderr
        $Publishers.Add($p)
        Write-Host ("Started {0} -> {1} (PID {2})" -f $id, $url, $p.Id)
    }

    Start-Sleep -Seconds 3
    $dead = @($Publishers | Where-Object { $_.HasExited })
    if ($dead.Count -gt 0) {
        throw "Some FFmpeg publishers exited early (PIDs: $(($dead | ForEach-Object { $_.Id }) -join ', ')). See $LogDir."
    }

    [ordered]@{
        StartedAt     = (Get-Date).ToString("o")
        RtspPort      = $RtspPort
        OwnsMediaMtx  = $OwnsMediaMtx
        MediaMtxPid   = if ($MediaMtxProc) { $MediaMtxProc.Id } else { $null }
        PublisherPids = @($Publishers | ForEach-Object { $_.Id })
        Streams       = $StreamUrls
    } | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $StateFile -Encoding UTF8

    Write-Host "`nAll $StreamCount RTSP streams are live on 127.0.0.1:$RtspPort!" -ForegroundColor Green
    Write-Host "Stop all publishers with: .\Stop-12x1080p-TestBench.ps1`n"
}
catch {
    foreach ($p in $Publishers) {
        if ($p -and -not $p.HasExited) { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue }
    }
    if ($OwnsMediaMtx -and $MediaMtxProc -and -not $MediaMtxProc.HasExited) {
        Stop-Process -Id $MediaMtxProc.Id -Force -ErrorAction SilentlyContinue
    }
    throw
}
