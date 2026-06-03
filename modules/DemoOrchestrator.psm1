# DemoOrchestrator.ps1
# Main orchestration engine for agent demo recording

function Start-AgentDemo {
    param(
        [Parameter(Mandatory=$true)]
        [string]$AgentPath,
        
        [Parameter(Mandatory=$false)]
        [string]$ConfigPath = ""
    )
    
    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host "     AGENT DEMO VIDEO CREATOR" -ForegroundColor Cyan
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host ""
    
    if (-not $ConfigPath) {
        $ConfigPath = Join-Path $PSScriptRoot "..\config\recording-settings.json"
    }
    
    $config = @{
        delays = @{
            betweenCommands = 3000
            introSlide = 5000
        }
        cleanup = @{
            deleteTestData = $true
        }
    }
    
    if (Test-Path $ConfigPath) {
        try {
            $config = Get-Content $ConfigPath -Raw | ConvertFrom-Json
            Write-Host "[OK] Configuration loaded" -ForegroundColor Green
        } catch {
            Write-Host "[WARN] Using default configuration" -ForegroundColor Yellow
        }
    }
    
    # Step 1: Check prerequisites
    Write-ProgressIndicator -Step 1 -Total 8 -Message "Checking prerequisites..."
    
    if (-not (Test-FFmpegInstalled)) {
        Show-FFmpegInstallInstructions
        return $false
    }
    Write-Success "FFmpeg found"
    
    # Step 2: Analyze agent folder
    Write-ProgressIndicator -Step 2 -Total 8 -Message "Analyzing agent folder..."
    
    if (-not (Test-Path $AgentPath)) {
        Write-Error "Agent folder not found: $AgentPath"
        return $false
    }
    
    $agentManifest = Get-AgentManifest -AgentPath $AgentPath
    Write-Success "Agent analyzed: $($agentManifest.AgentName)"
    Write-Host "  Commands found: $($agentManifest.Commands.Count)" -ForegroundColor Gray
    Write-Host "  Scripts: $($agentManifest.Scripts.Count)" -ForegroundColor Gray
    Write-Host "  Executables: $($agentManifest.Executables.Count)" -ForegroundColor Gray
    
    # Step 3: Generate test data
    Write-ProgressIndicator -Step 3 -Total 8 -Message "Generating test data..."
    
    $testData = New-AllTestData -AgentPath $AgentPath -AgentName $agentManifest.AgentName
    Write-Success "Test data created ($($testData.Files.Count) files)"
    
    # Step 4: Prepare output directory
    Write-ProgressIndicator -Step 4 -Total 8 -Message "Preparing output directory..."
    
    $videoDemoDir = Join-Path $AgentPath "video demo"
    if (-not (Test-Path $videoDemoDir)) {
        New-Item -ItemType Directory -Path $videoDemoDir -Force | Out-Null
    }
    
    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $videoFileName = "$($agentManifest.AgentName)-demo-$timestamp.mp4"
    $videoOutputPath = Join-Path $videoDemoDir $videoFileName
    
    Write-Success "Output directory ready"
    
    # Step 5: Start recording
    Write-ProgressIndicator -Step 5 -Total 8 -Message "Starting recording..."
    
    try {
        Start-Recording -OutputPath $videoOutputPath -Config $config.video
        Write-RecordingIndicator -IsRecording $true
    } catch {
        Write-Error "Failed to start recording: $_"
        return $false
    }
    
    # Step 6: Show intro slide
    Write-ProgressIndicator -Step 6 -Total 8 -Message "Showing intro slide..."
    
    Write-IntroBanner `
        -AgentName $agentManifest.AgentName `
        -Version $agentManifest.Version `
        -Description $agentManifest.Description `
        -CommandCount $agentManifest.Commands.Count
    
    Write-Host "Intro slide displayed for $($config.delays.introSlide / 1000) seconds..." -ForegroundColor Gray
    Start-Sleep -Milliseconds $config.delays.introSlide
    
    # Step 7: Execute commands
    Write-ProgressIndicator -Step 7 -Total 8 -Message "Executing agent commands..."
    
    Show-AgentStructure -AgentPath $AgentPath
    
    Invoke-DemoCommands `
        -AgentManifest $agentManifest `
        -TestDataPath $testData.Path `
        -DelayBetweenCommands $config.delays.betweenCommands
    
    Write-Host ""
    Write-SectionBanner "Demo Complete!"
    Write-Host ""
    Write-Host "All commands demonstrated successfully" -ForegroundColor Green
    Write-Host ""
    
    # Step 8: Stop recording and cleanup
    Write-ProgressIndicator -Step 8 -Total 8 -Message "Finalizing video..."
    
    Stop-Recording
    Start-Sleep -Milliseconds 1000
    
    $videoInfo = Get-VideoInfo -VideoPath $videoOutputPath
    
    if ($config.cleanup.deleteTestData) {
        Remove-TestData -AgentPath $AgentPath -AgentName $agentManifest.AgentName
    }
    
    Write-VideoInfo `
        -VideoPath $videoInfo.Path `
        -Duration $videoInfo.Duration `
        -Size $videoInfo.Size
    
    Write-Host "Demo video creation complete!" -ForegroundColor Green
    Write-Host ""
    
    return $true
}

Export-ModuleMember -Function Start-AgentDemo