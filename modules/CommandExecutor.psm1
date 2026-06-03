# CommandExecutor.ps1
# Executes agent commands during demo

function Invoke-AgentCommand {
    param(
        [Parameter(Mandatory=$true)]
        [hashtable]$Command,
        
        [Parameter(Mandatory=$false)]
        [string]$TestDataPath = "",
        
        [Parameter(Mandatory=$false)]
        [int]$Timeout = 30000
    )
    
    $commandName = $command.Name
    $scriptPath = $command.ScriptPath
    $commandType = $command.Type
    
    Write-Host ""
    Write-Host "Executing: $commandName ($commandType)" -ForegroundColor Cyan
    
    try {
        $output = ""
        $startTime = Get-Date
        
        switch ($commandType) {
            'Script' {
                if (Test-Path $scriptPath) {
                    $params = @{}
                    if ($TestDataPath) {
                        $jsonFile = Join-Path $TestDataPath "input.json"
                        if (Test-Path $jsonFile) {
                            $params['Input'] = $jsonFile
                        }
                    }
                    $output = & $scriptPath @params 2>&1 | Out-String
                } else {
                    $output = "Script not found: $scriptPath"
                }
            }
            'Function' {
                $output = "Function execution: $commandName"
            }
            'Executable' {
                if (Test-Path $scriptPath) {
                    $output = & $scriptPath 2>&1 | Out-String
                } else {
                    $output = "Executable not found: $scriptPath"
                }
            }
            'Command' {
                $output = "Command: $commandName"
            }
            'Batch' {
                if (Test-Path $scriptPath) {
                    $output = & $scriptPath 2>&1 | Out-String
                }
            }
            default {
                $output = "Unknown command type: $commandType"
            }
        }
        
        $elapsed = (Get-Date) - $startTime
        Write-Host "Completed in $($elapsed.TotalSeconds.ToString('0.00'))s" -ForegroundColor Gray
        
        if ($output -and $output.Trim()) {
            Write-Host $output.Trim() -ForegroundColor Gray
        }
        
        return $true
    } catch {
        Write-Host "Error: $_" -ForegroundColor Red
        return $false
    }
}

function Invoke-DemoCommands {
    param(
        [Parameter(Mandatory=$true)]
        [PSCustomObject]$AgentManifest,
        
        [Parameter(Mandatory=$false)]
        [string]$TestDataPath = "",
        
        [Parameter(Mandatory=$false)]
        [int]$DelayBetweenCommands = 3000
    )
    
    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host "  EXECUTING AGENT COMMANDS" -ForegroundColor Cyan
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host ""
    
    $commandCount = 0
    $totalCommands = $AgentManifest.Commands.Count
    
    if ($totalCommands -eq 0) {
        Write-Host "No commands found in agent folder" -ForegroundColor Yellow
        Write-Host "Displaying agent folder structure instead..." -ForegroundColor Yellow
        Write-Host ""
        
        Get-ChildItem -Path $AgentManifest.Path -Recurse -File | 
            Select-Object -First 20 | 
            ForEach-Object {
                Write-Host "  $($_.FullName.Replace($AgentManifest.Path, ''))" -ForegroundColor Gray
            }
        
        return
    }
    
    foreach ($command in $AgentManifest.Commands) {
        $commandCount++
        
        Write-Host "[$commandCount/$totalCommands] " -ForegroundColor Yellow -NoNewline
        Write-Host "Command: $($command.Name)" -ForegroundColor White
        
        Invoke-AgentCommand -Command $command -TestDataPath $TestDataPath
        
        if ($commandCount -lt $totalCommands) {
            Write-Host "Waiting ${DelayBetweenCommands}ms..." -ForegroundColor Gray
            Start-Sleep -Milliseconds $DelayBetweenCommands
        }
    }
    
    Write-Host ""
    Write-Host "[OK] All commands executed" -ForegroundColor Green
}

function Show-AgentStructure {
    param(
        [Parameter(Mandatory=$true)]
        [string]$AgentPath
    )
    
    Write-Host ""
    Write-Host "Agent Folder Structure:" -ForegroundColor Cyan
    Write-Host ""
    
    $items = Get-ChildItem -Path $AgentPath -Force | Select-Object -First 15
    foreach ($item in $items) {
        $type = if ($item.PSIsContainer) { "[DIR]" } else { "[FL]" }
        Write-Host "  $type $($item.Name)" -ForegroundColor Gray
    }
    
    $totalCount = (Get-ChildItem -Path $AgentPath -Recurse -File).Count
    if ($totalCount -gt 15) {
        $remaining = $totalCount - 15
        Write-Host "  ... and $remaining more files" -ForegroundColor Gray
    }
    
    Write-Host ""
}

Export-ModuleMember -Function Invoke-AgentCommand, Invoke-DemoCommands, Show-AgentStructure