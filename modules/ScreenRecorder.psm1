# ScreenRecorder.ps1
# Manages screen recording using FFmpeg

$script:ffmpegProcess = $null
$script:originalResolution = $null

function Test-FFmpegInstalled {
    try {
        $ffmpeg = Get-Command ffmpeg -ErrorAction Stop
        return $true
    } catch {
        return $false
    }
}

function Get-FFmpegPath {
    try {
        $ffmpeg = Get-Command ffmpeg -ErrorAction Stop
        return $ffmpeg.Source
    } catch {
        return $null
    }
}

function Get-CurrentResolution {
    Add-Type -AssemblyName System.Windows.Forms
    $screen = [System.Windows.Forms.Screen]::PrimaryScreen
    $bounds = $screen.Bounds
    return @{
        Width = $bounds.Width
        Height = $bounds.Height
    }
}

function Start-Recording {
    param(
        [Parameter(Mandatory=$true)]
        [string]$OutputPath,
        
        [Parameter(Mandatory=$false)]
        [hashtable]$Config = @{}
    )
    
    $ffmpegPath = Get-FFmpegPath
    if (-not $ffmpegPath) {
        throw "FFmpeg not found. Please install FFmpeg first."
    }
    
    $resolution = Get-CurrentResolution
    $width = $resolution.Width
    $height = $resolution.Height
    
    $arguments = @(
        '-f', 'gdigrab',
        '-framerate', '30',
        '-i', 'desktop',
        '-vf', "scale=${width}:${height}",
        '-c:v', 'libx264',
        '-preset', 'slow',
        '-crf', '18',
        '-pix_fmt', 'yuv420p',
        '-profile:v', 'high',
        '-y',
        $OutputPath
    )
    
    Write-Host "Starting FFmpeg recording..." -ForegroundColor Cyan
    Write-Host "  Resolution: ${width}x${height}" -ForegroundColor Gray
    Write-Host "  FPS: 30" -ForegroundColor Gray
    Write-Host "  Codec: H.264 (CRF 18)" -ForegroundColor Gray
    Write-Host "  Output: $OutputPath" -ForegroundColor Gray
    
    $startInfo = New-Object System.Diagnostics.ProcessStartInfo
    $startInfo.FileName = $ffmpegPath
    $startInfo.Arguments = $arguments -join ' '
    $startInfo.UseShellExecute = $false
    $startInfo.CreateNoWindow = $true
    $startInfo.RedirectStandardOutput = $true
    $startInfo.RedirectStandardError = $true
    
    $script:ffmpegProcess = New-Object System.Diagnostics.Process
    $script:ffmpegProcess.StartInfo = $startInfo
    $script:ffmpegProcess.Start() | Out-Null
    
    Start-Sleep -Milliseconds 500
    
    if ($script:ffmpegProcess.HasExited) {
        $errorOutput = $script:ffmpegProcess.StandardError.ReadToEnd()
        throw "FFmpeg failed to start: $errorOutput"
    }
    
    Write-Host "[OK] Recording started" -ForegroundColor Green
    return $true
}

function Stop-Recording {
    if ($script:ffmpegProcess -and -not $script:ffmpegProcess.HasExited) {
        Write-Host "Stopping recording..." -ForegroundColor Cyan
        
        $script:ffmpegProcess.Kill()
        $script:ffmpegProcess.WaitForExit(2000)
        $script:ffmpegProcess.Dispose()
        $script:ffmpegProcess = $null
        
        Start-Sleep -Milliseconds 500
        
        Write-Host "[OK] Recording stopped" -ForegroundColor Green
        return $true
    } else {
        Write-Warning "No active recording found"
        return $false
    }
}

function Get-VideoInfo {
    param(
        [Parameter(Mandatory=$true)]
        [string]$VideoPath
    )
    
    if (-not (Test-Path $VideoPath)) {
        return $null
    }
    
    $file = Get-Item $VideoPath
    $sizeMB = [Math]::Round($file.Length / 1MB, 2)
    
    $duration = "Unknown"
    $ffmpegPath = Get-FFmpegPath
    if ($ffmpegPath) {
        try {
            $ffprobe = $ffmpegPath -replace 'ffmpeg.exe', 'ffprobe.exe'
            if (Test-Path $ffprobe) {
                $output = & $ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 $VideoPath 2>&1
                if ($output -match '^\d+\.?\d*$') {
                    $seconds = [double]$output
                    $minutes = [Math]::Floor($seconds / 60)
                    $secs = [Math]::Floor($seconds % 60)
                    $duration = "{0:D2}:{1:D2}" -f $minutes, $secs
                }
            }
        } catch {
            # Ignore ffprobe errors
        }
    }
    
    return @{
        Path = $VideoPath
        Size = "$sizeMB MB"
        Duration = $duration
        Exists = $true
    }
}

function Show-FFmpegInstallInstructions {
    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Red
    Write-Host "FFmpeg not found!" -ForegroundColor Red
    Write-Host "============================================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please install FFmpeg using one of these methods:" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Option 1: Chocolatey (recommended)" -ForegroundColor Cyan
    Write-Host "  choco install ffmpeg" -ForegroundColor White
    Write-Host ""
    Write-Host "Option 2: Scoop" -ForegroundColor Cyan
    Write-Host "  scoop install ffmpeg" -ForegroundColor White
    Write-Host ""
    Write-Host "Option 3: Manual installation" -ForegroundColor Cyan
    Write-Host "  1. Download from: https://ffmpeg.org/download.html" -ForegroundColor White
    Write-Host "  2. Extract to C:\ffmpeg" -ForegroundColor White
    Write-Host "  3. Add C:\ffmpeg\bin to PATH environment variable" -ForegroundColor White
    Write-Host "  4. Restart PowerShell" -ForegroundColor White
    Write-Host ""
    Write-Host "After installation, run this script again." -ForegroundColor Yellow
    Write-Host ""
}

Export-ModuleMember -Function Test-FFmpegInstalled, Get-FFmpegPath, Get-CurrentResolution,
                      Start-Recording, Stop-Recording, Get-VideoInfo, Show-FFmpegInstallInstructions