# SETUP.ps1
# Installs required dependencies for Agent Demo Video Creator
#
# Usage: .\SETUP.ps1

Write-Host ""
Write-Host "╔══════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║     AGENT DEMO VIDEO CREATOR - SETUP                     ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Check PowerShell version
Write-Host "Checking PowerShell version..." -ForegroundColor Yellow
$psVersion = $PSVersionTable.PSVersion.Major
Write-Host "  PowerShell Version: $psVersion" -ForegroundColor Gray

if ($psVersion -lt 5) {
    Write-Host "  ✗ PowerShell 5.1 or higher required" -ForegroundColor Red
    Write-Host "  Please upgrade PowerShell and run this script again." -ForegroundColor Yellow
    exit 1
} else {
    Write-Host "  ✓ PowerShell version OK" -ForegroundColor Green
}

Write-Host ""

# Check if Chocolatey is installed
Write-Host "Checking package managers..." -ForegroundColor Yellow
$chocoInstalled = $false
$scoopInstalled = $false

if (Get-Command choco -ErrorAction SilentlyContinue) {
    Write-Host "  ✓ Chocolatey found" -ForegroundColor Green
    $chocoInstalled = $true
}

if (Get-Command scoop -ErrorAction SilentlyContinue) {
    Write-Host "  ✓ Scoop found" -ForegroundColor Green
    $scoopInstalled = $true
}

if (-not $chocoInstalled -and -not $scoopInstalled) {
    Write-Host "  ℹ No package manager found (Chocolatey or Scoop)" -ForegroundColor Yellow
    Write-Host "  FFmpeg will need to be installed manually" -ForegroundColor Gray
}

Write-Host ""

# Check FFmpeg
Write-Host "Checking FFmpeg..." -ForegroundColor Yellow
$ffmpeg = Get-Command ffmpeg -ErrorAction SilentlyContinue

if ($ffmpeg) {
    Write-Host "  ✓ FFmpeg already installed" -ForegroundColor Green
    Write-Host "    Location: $($ffmpeg.Source)" -ForegroundColor Gray
    
    try {
        $version = & ffmpeg -version 2>&1 | Select-Object -First 1
        Write-Host "    Version: $version" -ForegroundColor Gray
    } catch {
        # Ignore version check errors
    }
} else {
    Write-Host "  ✗ FFmpeg not found" -ForegroundColor Red
    Write-Host ""
    Write-Host "  Installing FFmpeg..." -ForegroundColor Cyan
    
    if ($chocoInstalled) {
        Write-Host "  Using Chocolatey..." -ForegroundColor Gray
        try {
            choco install ffmpeg -y
            Write-Host "  ✓ FFmpeg installed via Chocolatey" -ForegroundColor Green
        } catch {
            Write-Host "  ✗ Chocolatey installation failed" -ForegroundColor Red
        }
    } elseif ($scoopInstalled) {
        Write-Host "  Using Scoop..." -ForegroundColor Gray
        try {
            scoop install ffmpeg
            Write-Host "  ✓ FFmpeg installed via Scoop" -ForegroundColor Green
        } catch {
            Write-Host "  ✗ Scoop installation failed" -ForegroundColor Red
        }
    } else {
        Write-Host ""
        Write-Host "  Manual installation required:" -ForegroundColor Yellow
        Write-Host "  1. Download from: https://ffmpeg.org/download.html" -ForegroundColor White
        Write-Host "  2. Extract to C:\ffmpeg" -ForegroundColor White
        Write-Host "  3. Add C:\ffmpeg\bin to PATH" -ForegroundColor White
        Write-Host "  4. Restart PowerShell and run: choco install ffmpeg" -ForegroundColor White
    }
}

Write-Host ""

# Check PSWriteColor module
Write-Host "Checking PSWriteColor module..." -ForegroundColor Yellow

if (Get-Module -ListAvailable -Name PSWriteColor) {
    Write-Host "  ✓ PSWriteColor already installed" -ForegroundColor Green
} else {
    Write-Host "  ℹ PSWriteColor not found, installing..." -ForegroundColor Yellow
    
    try {
        Install-Module -Name PSWriteColor -Scope CurrentUser -Force -AllowClobber
        Write-Host "  ✓ PSWriteColor installed" -ForegroundColor Green
    } catch {
        Write-Host "  ⚠ PSWriteColor installation failed" -ForegroundColor Red
        Write-Host "    Error: $_" -ForegroundColor Gray
        Write-Host "    The script will still work with basic colors" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "══════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  SETUP COMPLETE" -ForegroundColor Green
Write-Host "══════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

# Verify FFmpeg one more time
$ffmpegFinal = Get-Command ffmpeg -ErrorAction SilentlyContinue
if ($ffmpegFinal) {
    Write-Host "✓ All dependencies installed successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "You can now run:" -ForegroundColor Cyan
    Write-Host "  .\AgentDemoCreator.ps1 -AgentPath `"C:\Path\To\Your\Agent`"" -ForegroundColor White
    Write-Host ""
} else {
    Write-Host "⚠ FFmpeg is still not installed." -ForegroundColor Yellow
    Write-Host "  Please install FFmpeg manually and try again." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Quick install with Chocolatey:" -ForegroundColor Cyan
    Write-Host "  choco install ffmpeg" -ForegroundColor White
    Write-Host ""
}

Write-Host "For help, run:" -ForegroundColor Cyan
Write-Host "  Get-Help .\AgentDemoCreator.ps1" -ForegroundColor White
Write-Host ""
