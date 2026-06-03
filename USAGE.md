# Agent Demo Video Creator - Usage Guide

## Setup (First Time Only)

### Step 1: Install FFmpeg

**Option A: Using Chocolatey (Recommended)**
```powershell
# Run as Administrator
choco install ffmpeg -y
```

**Option B: Using Scoop**
```powershell
scoop install ffmpeg
```

**Option C: Manual Installation**
1. Download from: https://ffmpeg.org/download.html
2. Extract to `C:\ffmpeg`
3. Add `C:\ffmpeg\bin` to your PATH environment variable
4. Restart PowerShell

### Step 2: Verify Installation
```powershell
ffmpeg -version
```

If you see version information, FFmpeg is installed correctly.

### Step 3: Run Setup Script (Optional)
```powershell
cd "C:\SunShine\Agents\Agent demo video creator"
.\SETUP.ps1
```

This will automatically install FFmpeg (if Chocolatey/Scoop available) and PSWriteColor module.

---

## Creating Your First Demo Video

### Basic Usage

```powershell
cd "C:\SunShine\Agents\Agent demo video creator"
.\AgentDemoCreator.ps1 -AgentPath "C:\Path\To\Your\Agent"
```

### Example

```powershell
.\AgentDemoCreator.ps1 -AgentPath "C:\Agents\my-super-agent"
```

### With Verbose Output

```powershell
.\AgentDemoCreator.ps1 -AgentPath "C:\Agents\my-super-agent" -Verbose
```

---

## What Happens During Demo Creation

### Phase 1: Analysis (30 seconds)
- Scans agent folder recursively
- Discovers all commands (.ps1, .exe, .bat files)
- Parses documentation (README.md, SKILL.md)
- Identifies entry points and capabilities

### Phase 2: Test Data Generation (10 seconds)
- Creates `test-data\<agent-name>\` folder
- Generates sample files:
  - `input.json` - Sample JSON data
  - `data.csv` - Sample tabular data
  - `sample.txt` - Sample text content
  - `data.xml` - Sample XML data

### Phase 3: Recording Setup (5 seconds)
- Creates `video demo\` output folder
- Starts FFmpeg screen capture
- Configures for high-quality 1080p30 recording

### Phase 4: Intro Slide (5 seconds)
- Displays agent name and version
- Shows description
- Lists command count
- Countdown timer

### Phase 5: Command Execution (varies)
- Shows agent folder structure
- Executes each discovered command
- Displays command banners
- Shows parameters and output
- 3-second delay between commands

### Phase 6: Finalization (10 seconds)
- Stops recording
- Generates video file
- Cleans up test data
- Displays video information

**Total Time**: ~2-5 minutes (depending on number of commands)

---

## Output

### Video Location
```
<AgentPath>\video demo\<agent-name>-demo-<timestamp>.mp4
```

**Example:**
```
C:\Agents\my-agent\video demo\my-agent-demo-20260603-143022.mp4
```

### Video Specifications
- **Format**: MP4 (H.264)
- **Resolution**: 1920x1080 (or your screen resolution)
- **Frame Rate**: 30 fps
- **Quality**: High (CRF 18)
- **Audio**: None
- **File Size**: ~50-100 MB per minute

---

## Configuration

Edit `config\recording-settings.json` to customize:

### Change Video Quality
```json
{
  "video": {
    "crf": 18,        // Lower = better quality (15-28)
    "preset": "slow", // slower = better compression
    "resolution": "1920x1080",
    "framerate": 30
  }
}
```

### Change Delays
```json
{
  "delays": {
    "betweenCommands": 3000,  // Milliseconds between commands
    "introSlide": 5000        // Intro slide duration
  }
}
```

### Disable Test Data Cleanup
```json
{
  "cleanup": {
    "deleteTestData": false
  }
}
```

---

## Troubleshooting

### "FFmpeg not found"
**Solution:**
```powershell
choco install ffmpeg -y
```

### "Access Denied"
**Solution:** Run PowerShell as Administrator

### Video Quality Too Low
**Solution:** Edit `config\recording-settings.json`:
```json
{
  "video": {
    "crf": 15,    // Lower number = better quality
    "preset": "slower"
  }
}
```

### Video File Too Large
**Solution:** Edit `config\recording-settings.json`:
```json
{
  "video": {
    "crf": 23,    // Higher number = smaller file
    "preset": "fast"
  }
}
```

### No Commands Found
**Cause:** Agent folder has no executable files

**Solution:** Ensure agent folder contains:
- `.ps1` PowerShell scripts
- `.exe` executables
- `.bat` or `.cmd` batch files
- `commands/`, `tools/`, or `scripts/` subdirectories

### Recording Stops Early
**Solutions:**
1. Don't minimize PowerShell window
2. Don't switch to other applications
3. Ensure sufficient disk space
4. Close unnecessary applications

---

## Tips for Best Results

### Before Recording
1. **Close unnecessary applications** - Reduces distractions
2. **Disable Windows notifications** - Settings > System > Notifications
3. **Clean desktop** - Remove unnecessary icons
4. **Set display to 1920x1080** (if possible) - For native resolution
5. **Use dark theme** - Better contrast for terminal

### During Recording
1. **Don't touch keyboard/mouse** - Let automation run
2. **Don't minimize window** - Keeps recording stable
3. **Stay patient** - Let the script complete

### After Recording
1. **Review video** - Check quality and completeness
2. **Edit if needed** - Use video editor for trimming
3. **Share** - Upload to your preferred platform

---

## Advanced Usage

### Custom Configuration File
```powershell
.\AgentDemoCreator.ps1 `
  -AgentPath "C:\Agents\my-agent" `
  -ConfigPath "C:\configs\custom-settings.json"
```

### Batch Processing Multiple Agents
```powershell
$agents = @(
  "C:\Agents\agent-1",
  "C:\Agents\agent-2",
  "C:\Agents\agent-3"
)

foreach ($agent in $agents) {
  .\AgentDemoCreator.ps1 -AgentPath $agent
}
```

### Integration with CI/CD
```powershell
# In your CI/CD pipeline
$exitCode = 0
.\AgentDemoCreator.ps1 -AgentPath $env:AGENT_PATH -Verbose

if ($LASTEXITCODE -ne 0) {
  Write-Error "Demo creation failed"
  $exitCode = 1
}

exit $exitCode
```

---

## Module Reference

### TerminalFormatter.psm1
Visual formatting functions:
- `Write-SectionBanner` - Section headers
- `Write-IntroBanner` - Intro slide
- `Write-ProgressIndicator` - Progress steps
- `Write-Success` - Success messages
- `Write-Error` - Error messages
- `Write-Info` - Info messages
- `Write-CommandBlock` - Command display
- `Write-RecordingIndicator` - Recording status
- `Write-VideoInfo` - Video summary

### AgentAnalyzer.psm1
Agent discovery functions:
- `Get-AgentManifest` - Analyze agent folder
- `Get-ExampleCommands` - Generate example commands

### TestDataGenerator.psm1
Test data creation:
- `New-AllTestData` - Create all test files
- `Remove-TestData` - Clean up test files

### ScreenRecorder.psm1
Recording control:
- `Test-FFmpegInstalled` - Check FFmpeg
- `Start-Recording` - Start capture
- `Stop-Recording` - Stop capture
- `Get-VideoInfo` - Get video metadata

### CommandExecutor.psm1
Command execution:
- `Invoke-AgentCommand` - Run single command
- `Invoke-DemoCommands` - Run all commands
- `Show-AgentStructure` - Display folder structure

### DemoOrchestrator.psm1
Main orchestration:
- `Start-AgentDemo` - Execute complete demo workflow

---

## Support

For issues or questions:
1. Check this USAGE.md file
2. Run with `-Verbose` flag
3. Verify all dependencies installed
4. Check FFmpeg version: `ffmpeg -version`

---

## License

MIT License - Free to use and modify.
