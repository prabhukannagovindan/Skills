# TerminalFormatter.ps1
# Provides visual enhancements for terminal output

function Write-SectionBanner {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Title,
        
        [Parameter(Mandatory=$false)]
        [int]$Width = 60
    )
    
    $border = "=" * $Width
    Write-Host ""
    Write-Host $border -ForegroundColor Cyan
    Write-Host $Title -ForegroundColor Cyan
    Write-Host $border -ForegroundColor Cyan
    Write-Host ""
}

function Write-IntroBanner {
    param(
        [Parameter(Mandatory=$true)]
        [string]$AgentName,
        
        [Parameter(Mandatory=$false)]
        [string]$Version = "1.0",
        
        [Parameter(Mandatory=$false)]
        [string]$Description = "",
        
        [Parameter(Mandatory=$false)]
        [int]$CommandCount = 0,
        
        [Parameter(Mandatory=$false)]
        [int]$Width = 60
    )
    
    Clear-Host
    
    $borderTop = "+" + ("-" * ($Width - 2)) + "+"
    $borderBottom = "+" + ("-" * ($Width - 2)) + "+"
    
    Write-Host $borderTop -ForegroundColor Cyan
    Write-Host "" -ForegroundColor Cyan
    Write-Host "AGENT DEMO" -ForegroundColor Cyan
    Write-Host "" -ForegroundColor Cyan
    Write-Host "$AgentName v$Version" -ForegroundColor White
    Write-Host "" -ForegroundColor Cyan
    
    if ($Description) {
        Write-Host "$Description" -ForegroundColor Gray
        Write-Host "" -ForegroundColor Cyan
    }
    
    Write-Host "Commands: $CommandCount" -ForegroundColor Yellow
    Write-Host "" -ForegroundColor Cyan
    Write-Host "Recording starting in 3..." -ForegroundColor Green
    Write-Host "" -ForegroundColor Cyan
    Write-Host $borderBottom -ForegroundColor Cyan
    Write-Host ""
}

function Write-ProgressIndicator {
    param(
        [Parameter(Mandatory=$true)]
        [int]$Step,
        
        [Parameter(Mandatory=$true)]
        [int]$Total,
        
        [Parameter(Mandatory=$true)]
        [string]$Message
    )
    
    $progressText = "[$Step/$Total] $Message"
    Write-Host ""
    Write-Host $progressText -ForegroundColor Yellow
}

function Write-Success {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Message
    )
    
    Write-Host "[OK] $Message" -ForegroundColor Green
}

function Write-Error {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Message
    )
    
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

function Write-Info {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Message
    )
    
    Write-Host "[INFO] $Message" -ForegroundColor Blue
}

function Write-CommandBlock {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Command,
        
        [Parameter(Mandatory=$false)]
        [string]$Output = ""
    )
    
    Write-Host ""
    Write-Host "> Command: " -ForegroundColor Yellow -NoNewline
    Write-Host $Command -ForegroundColor White
    
    if ($Output) {
        Write-Host ""
        Write-Host "Output:" -ForegroundColor Cyan
        Write-Host $Output -ForegroundColor Gray
    }
}

function Write-RecordingIndicator {
    param(
        [Parameter(Mandatory=$false)]
        [bool]$IsRecording = $true
    )
    
    if ($IsRecording) {
        Write-Host ""
        Write-Host "[REC] RECORDING IN PROGRESS..." -ForegroundColor Red -BackgroundColor Black
        Write-Host ""
    }
}

function Write-VideoInfo {
    param(
        [Parameter(Mandatory=$true)]
        [string]$VideoPath,
        
        [Parameter(Mandatory=$false)]
        [string]$Duration = "",
        
        [Parameter(Mandatory=$false)]
        [string]$Size = ""
    )
    
    Write-Host ""
    Write-SectionBanner "Demo Complete!"
    
    Write-Host ""
    Write-Host "Video saved: " -ForegroundColor Cyan -NoNewline
    Write-Host $VideoPath -ForegroundColor White
    
    if ($Duration) {
        Write-Host "Duration: $Duration" -ForegroundColor Cyan
    }
    
    if ($Size) {
        Write-Host "Size: $Size" -ForegroundColor Cyan
    }
    
    Write-Host "Test files cleaned: [OK]" -ForegroundColor Green
    Write-Host ""
}

Export-ModuleMember -Function Write-SectionBanner, Write-IntroBanner, Write-ProgressIndicator, 
                      Write-Success, Write-Error, Write-Info, Write-CommandBlock, 
                      Write-RecordingIndicator, Write-VideoInfo
