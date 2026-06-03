# TestDataGenerator.ps1
# Creates test input files for agent demonstrations

function New-TestDataDirectory {
    param(
        [Parameter(Mandatory=$true)]
        [string]$AgentPath,
        
        [Parameter(Mandatory=$true)]
        [string]$AgentName
    )
    
    $testDataPath = Join-Path $AgentPath "test-data"
    $agentTestDataPath = Join-Path $testDataPath $AgentName
    
    if (-not (Test-Path $agentTestDataPath)) {
        New-Item -ItemType Directory -Path $agentTestDataPath -Force | Out-Null
    }
    
    return $agentTestDataPath
}

function New-TestJsonFile {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Path,
        
        [Parameter(Mandatory=$false)]
        [string]$FileName = "input.json"
    )
    
    $testData = @{
        skill = "demo"
        test = $true
        timestamp = (Get-Date -Format "o")
        data = @(
            @{ id = 1; name = "Test Item 1"; value = 100 },
            @{ id = 2; name = "Test Item 2"; value = 200 },
            @{ id = 3; name = "Test Item 3"; value = 300 }
        )
        config = @{
            verbose = $true
            outputFormat = "json"
            maxItems = 10
        }
    }
    
    $filePath = Join-Path $Path $FileName
    $testData | ConvertTo-Json -Depth 10 | Set-Content -Path $filePath -Encoding UTF8
    
    return $filePath
}

function New-TestCsvFile {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Path,
        
        [Parameter(Mandatory=$false)]
        [string]$FileName = "data.csv"
    )
    
    $filePath = Join-Path $Path $FileName
    
    $csvContent = @"
id,name,value,category,timestamp
1,Test Item Alpha,100,A,$(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
2,Test Item Beta,200,B,$(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
3,Test Item Gamma,300,A,$(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
4,Test Item Delta,400,C,$(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
5,Test Item Epsilon,500,B,$(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
"@
    
    $csvContent | Set-Content -Path $filePath -Encoding UTF8
    
    return $filePath
}

function New-TestTextFile {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Path,
        
        [Parameter(Mandatory=$false)]
        [string]$FileName = "sample.txt"
    )
    
    $filePath = Join-Path $Path $FileName
    
    $textContent = @"
This is a sample text file for testing purposes.
It contains multiple lines of text that can be used
to test text processing capabilities.

Key Information:
- Test ID: DEMO-001
- Created: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
- Purpose: Agent demonstration video
- Status: Active

Additional Notes:
This file serves as a simple test input for agents
that process text files. It includes various formats
of data such as numbers, dates, and structured information.

End of test file.
"@
    
    $textContent | Set-Content -Path $filePath -Encoding UTF8
    
    return $filePath
}

function New-TestXmlFile {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Path,
        
        [Parameter(Mandatory=$false)]
        [string]$FileName = "data.xml"
    )
    
    $filePath = Join-Path $Path $FileName
    
    $xmlContent = @"
<?xml version="1.0" encoding="UTF-8"?>
<testData>
    <metadata>
        <created>$(Get-Date -Format "yyyy-MM-ddTHH:mm:ss")</created>
        <purpose>Agent demonstration</purpose>
        <version>1.0</version>
    </metadata>
    <items>
        <item id="1">
            <name>Test Item Alpha</name>
            <value>100</value>
            <category>A</category>
        </item>
        <item id="2">
            <name>Test Item Beta</name>
            <value>200</value>
            <category>B</category>
        </item>
        <item id="3">
            <name>Test Item Gamma</name>
            <value>300</value>
            <category>A</category>
        </item>
    </items>
    <config>
        <setting name="verbose">true</setting>
        <setting name="maxItems">10</setting>
        <setting name="outputFormat">xml</setting>
    </config>
</testData>
"@
    
    $xmlContent | Set-Content -Path $filePath -Encoding UTF8
    
    return $filePath
}

function New-AllTestData {
    param(
        [Parameter(Mandatory=$true)]
        [string]$AgentPath,
        
        [Parameter(Mandatory=$true)]
        [string]$AgentName,
        
        [Parameter(Mandatory=$false)]
        [string[]]$FileTypes = @('json', 'csv', 'txt', 'xml')
    )
    
    $testDataPath = New-TestDataDirectory -AgentPath $AgentPath -AgentName $AgentName
    $createdFiles = @()
    
    Write-Host ""
    Write-Host "Generating test data files..." -ForegroundColor Cyan
    
    if ($FileTypes -contains 'json') {
        $file = New-TestJsonFile -Path $testDataPath
        Write-Host "  [OK] Created: $file" -ForegroundColor Green
        $createdFiles += $file
    }
    
    if ($FileTypes -contains 'csv') {
        $file = New-TestCsvFile -Path $testDataPath
        Write-Host "  [OK] Created: $file" -ForegroundColor Green
        $createdFiles += $file
    }
    
    if ($FileTypes -contains 'txt') {
        $file = New-TestTextFile -Path $testDataPath
        Write-Host "  [OK] Created: $file" -ForegroundColor Green
        $createdFiles += $file
    }
    
    if ($FileTypes -contains 'xml') {
        $file = New-TestXmlFile -Path $testDataPath
        Write-Host "  [OK] Created: $file" -ForegroundColor Green
        $createdFiles += $file
    }
    
    Write-Host ""
    
    return @{
        Path = $testDataPath
        Files = $createdFiles
    }
}

function Remove-TestData {
    param(
        [Parameter(Mandatory=$true)]
        [string]$AgentPath,
        
        [Parameter(Mandatory=$true)]
        [string]$AgentName
    )
    
    $testDataPath = Join-Path $AgentPath "test-data"
    
    if (Test-Path $testDataPath) {
        Remove-Item -Path $testDataPath -Recurse -Force
        Write-Host "[OK] Test data cleaned up" -ForegroundColor Green
    }
}

Export-ModuleMember -Function New-AllTestData, Remove-TestData
