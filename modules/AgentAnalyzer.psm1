# AgentAnalyzer.ps1
# Scans agent folder and discovers commands/capabilities

function Get-AgentManifest {
    param(
        [Parameter(Mandatory=$true)]
        [string]$AgentPath
    )
    
    $manifest = @{
        AgentName = Split-Path $AgentPath -Leaf
        Path = $AgentPath
        Description = ""
        Version = "1.0"
        Commands = @()
        EntryPoints = @()
        Scripts = @()
        Executables = @()
        RequiredInputs = @()
        DocumentationFiles = @()
    }
    
    # Look for manifest files
    $manifestFiles = @('agent.json', 'config.json', 'manifest.json', 'package.json')
    foreach ($file in $manifestFiles) {
        $filePath = Join-Path $AgentPath $file
        if (Test-Path $filePath) {
            try {
                $content = Get-Content $filePath -Raw | ConvertFrom-Json
                if ($content.name) { $manifest.AgentName = $content.name }
                if ($content.version) { $manifest.Version = $content.version }
                if ($content.description) { $manifest.Description = $content.description }
                if ($content.commands) { $manifest.Commands = $content.commands }
            } catch {
                Write-Warning "Failed to parse $file"
            }
            break
        }
    }
    
    # Look for documentation
    $docFiles = @('SKILL.md', 'README.md', 'USAGE.md', 'GUIDE.md')
    foreach ($file in $docFiles) {
        $filePath = Join-Path $AgentPath $file
        if (Test-Path $filePath) {
            $manifest.DocumentationFiles += $filePath
            # Try to extract description from first lines
            if (-not $manifest.Description) {
                $content = Get-Content $filePath -TotalCount 10 -Raw
                $manifest.Description = ($content -split "`n" | Select-Object -First 3) -join " "
            }
        }
    }
    
    # Find PowerShell scripts
    $ps1Files = Get-ChildItem -Path $AgentPath -Filter *.ps1 -Recurse -File
    foreach ($file in $ps1Files) {
        $relativePath = $file.FullName.Replace($AgentPath, '').TrimStart('\')
        
        # Check if it's an entry point (main, run, agent, start)
        $fileName = $file.BaseName.ToLower()
        if ($fileName -match '^(main|run|agent|start|invoke|execute)$') {
            $manifest.EntryPoints += @{
                Path = $file.FullName
                RelativePath = $relativePath
                Type = 'PowerShell'
            }
            
            # Extract functions from the script
            $functions = Extract-FunctionsFromFile -FilePath $file.FullName
            foreach ($func in $functions) {
                $manifest.Commands += @{
                    Name = $func
                    Type = 'Function'
                    ScriptPath = $relativePath
                    Parameters = @()
                }
            }
        } else {
            # Regular script - treat as standalone command
            $manifest.Scripts += @{
                Path = $file.FullName
                RelativePath = $relativePath
                Type = 'PowerShell'
                Name = $file.BaseName
            }
            
            $manifest.Commands += @{
                Name = $file.BaseName
                Type = 'Script'
                ScriptPath = $relativePath
                Parameters = Extract-ParametersFromFile -FilePath $file.FullName
            }
        }
    }
    
    # Find executables
    $exeFiles = Get-ChildItem -Path $AgentPath -Filter *.exe -Recurse -File
    foreach ($file in $exeFiles) {
        $relativePath = $file.FullName.Replace($AgentPath, '').TrimStart('\')
        $manifest.Executables += @{
            Path = $file.FullName
            RelativePath = $relativePath
            Type = 'Executable'
            Name = $file.BaseName
        }
        
        $manifest.Commands += @{
            Name = $file.BaseName
            Type = 'Executable'
            ScriptPath = $relativePath
            Parameters = @()
        }
    }
    
    # Find batch files
    $batFiles = Get-ChildItem -Path $AgentPath -Include *.bat, *.cmd -Recurse -File
    foreach ($file in $batFiles) {
        $relativePath = $file.FullName.Replace($AgentPath, '').TrimStart('\')
        $manifest.Commands += @{
            Name = $file.BaseName
            Type = 'Batch'
            ScriptPath = $relativePath
            Parameters = @()
        }
    }
    
    # Look for command directories
    $commandDirs = @('commands', 'tools', 'scripts', 'bin')
    foreach ($dirName in $commandDirs) {
        $dirPath = Join-Path $AgentPath $dirName
        if (Test-Path $dirPath) {
            # Get all executables in command directory
            Get-ChildItem -Path $dirPath -File | ForEach-Object {
                if ($_.Extension -in @('.ps1', '.exe', '.bat', '.cmd')) {
                    $relativePath = $_.FullName.Replace($AgentPath, '').TrimStart('\')
                    $manifest.Commands += @{
                        Name = $_.BaseName
                        Type = 'Command'
                        ScriptPath = $relativePath
                        Parameters = @()
                    }
                }
            }
        }
    }
    
    # Identify required inputs by scanning for common patterns
    $inputPatterns = @('*.json', '*.csv', '*.txt', '*.xml', '*.input', '*.data')
    foreach ($pattern in $inputPatterns) {
        $files = Get-ChildItem -Path $AgentPath -Filter $pattern -Recurse -File | Select-Object -First 3
        if ($files) {
            $extension = [System.IO.Path]::GetExtension($pattern).TrimStart('.')
            if ($extension -and $manifest.RequiredInputs -notcontains $extension) {
                $manifest.RequiredInputs += $extension
            }
        }
    }
    
    return [PSCustomObject]$manifest
}

function Extract-FunctionsFromFile {
    param(
        [Parameter(Mandatory=$true)]
        [string]$FilePath
    )
    
    $functions = @()
    try {
        $content = Get-Content $FilePath -Raw
        # Match function declarations
        $matches = [regex]::Matches($content, 'function\s+([A-Za-z0-9_-]+)\s*\{')
        foreach ($match in $matches) {
            $functions += $match.Groups[1].Value
        }
    } catch {
        Write-Warning "Failed to extract functions from $FilePath"
    }
    return $functions
}

function Extract-ParametersFromFile {
    param(
        [Parameter(Mandatory=$true)]
        [string]$FilePath
    )
    
    $parameters = @()
    try {
        $content = Get-Content $FilePath -Raw
        # Match param block
        if ($content -match 'param\s*\((.*?)\)') {
            $paramBlock = $matches[1]
            # Extract parameter names
            $paramMatches = [regex]::Matches($paramBlock, '\[Parameter.*?\]\s*\$([A-Za-z0-9_-]+)')
            foreach ($match in $paramMatches) {
                $parameters += $match.Groups[1].Value
            }
        }
    } catch {
        Write-Warning "Failed to extract parameters from $FilePath"
    }
    return $parameters
}

function Get-ExampleCommands {
    param(
        [Parameter(Mandatory=$true)]
        [PSCustomObject]$Manifest
    )
    
    $examples = @()
    
    # Generate example commands based on discovered scripts
    foreach ($command in $Manifest.Commands) {
        if ($command.Type -eq 'Script') {
            $example = ".\$($command.ScriptPath)"
            if ($command.Parameters -and $command.Parameters.Count -gt 0) {
                $example += " -$($command.Parameters[0]) `".\test-data\$($Manifest.AgentName)\input.json`""
            }
            $examples += $example
        } elseif ($command.Type -eq 'Executable' -or $command.Type -eq 'Command') {
            $examples += ".\$($command.ScriptPath)"
        }
    }
    
    # If no commands found, create a generic example
    if ($examples.Count -eq 0) {
        $examples += "# No executable commands found"
        $examples += "# Agent folder structure will be displayed"
    }
    
    return $examples
}

Export-ModuleMember -Function Get-AgentManifest, Get-ExampleCommands
