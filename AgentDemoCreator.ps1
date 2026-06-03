# AgentDemoCreator.ps1
# Main entry point for Agent Demo Video Creator
# 
# Usage:
#   .\AgentDemoCreator.ps1 -AgentPath "C:\Agents\my-agent"
#
# Example:
#   .\AgentDemoCreator.ps1 -AgentPath "C:\Path\To\Your\Agent"

[CmdletBinding()]
param(
    [Parameter(Mandatory=$true, HelpMessage="Path to the agent folder")]
    [string]$AgentPath,
    
    [Parameter(Mandatory=$false, HelpMessage="Path to configuration file")]
    [string]$ConfigPath = "",
    
    [Parameter(Mandatory=$false, HelpMessage="Show verbose output")]
    [switch]$Verbose
)

$ErrorActionPreference = "Stop"

$modulePath = Join-Path $PSScriptRoot "modules"
$modules = @(
    'TerminalFormatter.psm1',
    'ScreenRecorder.psm1',
    'AgentAnalyzer.psm1',
    'TestDataGenerator.psm1',
    'CommandExecutor.psm1',
    'DemoOrchestrator.psm1'
)

Write-Host ""
Write-Host "Loading modules..." -ForegroundColor Cyan

foreach ($module in $modules) {
    $moduleFile = Join-Path $modulePath $module
    if (Test-Path $moduleFile) {
        try {
            Import-Module $moduleFile -Force -ErrorAction Stop
            if ($Verbose) {
                Write-Host "  [OK] Loaded: $module" -ForegroundColor Green
            }
        } catch {
            Write-Host "  [FAIL] Failed to load: $module" -ForegroundColor Red
            Write-Host "    Error: $_" -ForegroundColor Red
            exit 1
        }
    } else {
        Write-Host "  [FAIL] Module not found: $module" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""

if (-not (Test-Path $AgentPath)) {
    Write-Error "Agent folder not found: $AgentPath"
    Write-Host ""
    Write-Host "Please provide a valid agent folder path." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Example usage:" -ForegroundColor Cyan
    Write-Host "  .\AgentDemoCreator.ps1 -AgentPath `"C:\Agents\my-agent`"" -ForegroundColor White
    Write-Host ""
    exit 1
}

$AgentPath = (Resolve-Path $AgentPath).Path

if (-not (Get-Module -ListAvailable -Name PSWriteColor)) {
    Write-Host "PSWriteColor module not found. Installing..." -ForegroundColor Yellow
    try {
        Install-Module -Name PSWriteColor -Scope CurrentUser -Force -AllowClobber
        Write-Host "[OK] PSWriteColor installed" -ForegroundColor Green
    } catch {
        Write-Host "[WARN] PSWriteColor installation failed. Continuing with basic colors..." -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  Agent: $(Split-Path $AgentPath -Leaf)" -ForegroundColor White
Write-Host "  Path: $AgentPath" -ForegroundColor Gray
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

try {
    $result = Start-AgentDemo -AgentPath $AgentPath -ConfigPath $ConfigPath
    
    if ($result) {
        Write-Host "[OK] Demo video created successfully!" -ForegroundColor Green
        Write-Host ""
        exit 0
    } else {
        Write-Host "[FAIL] Demo creation failed" -ForegroundColor Red
        Write-Host ""
        exit 1
    }
} catch {
    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Red
    Write-Host "  ERROR: $_" -ForegroundColor Red
    Write-Host "============================================================" -ForegroundColor Red
    Write-Host ""
    
    if ($Verbose) {
        Write-Host "Stack trace:" -ForegroundColor Yellow
        Write-Host $_.ScriptStackTrace -ForegroundColor Gray
    }
    
    exit 1
}