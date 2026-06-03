# Agent Demo Video Creator

Automated tool for creating high-quality demo videos of AI agents and skills.

## Features

- ✅ **Automatic Agent Analysis** - Scans agent folders to discover commands and capabilities
- ✅ **Test Data Generation** - Creates realistic sample input files (JSON, CSV, TXT, XML)
- ✅ **High-Quality Recording** - 1080p30 screen capture with H.264 encoding (CRF 18)
- ✅ **Professional Presentation** - Colored banners, progress indicators, command formatting
- ✅ **Automated Execution** - Runs all discovered commands with configurable delays
- ✅ **Auto-Cleanup** - Removes test files after demo completion
- ✅ **Intro/Outro Slides** - Professional title cards for polished videos

## Requirements

- **Windows 10/11**
- **PowerShell 5.1+**
- **FFmpeg** (for screen recording)
- **PSWriteColor** module (for colored output)

## Quick Start

### 1. Install Dependencies

Run the setup script:

```powershell
.\SETUP.ps1
```

This will:
- Check for FFmpeg and install it if missing (via Chocolatey/Scoop)
- Install the PSWriteColor PowerShell module
- Verify all dependencies

**Manual FFmpeg Installation** (if setup fails):

```powershell
# Using Chocolatey
choco install ffmpeg

# Using Scoop
scoop install ffmpeg
```

### 2. Create Demo Video

```powershell
.\AgentDemoCreator.ps1 -AgentPath "C:\Path\To\Your\Agent"
```

**Example:**

```powershell
.\AgentDemoCreator.ps1 -AgentPath "C:\Agents\my-super-agent"
```

## Output

The demo video will be saved to:

```
<AgentPath>\video demo\<agent-name>-demo-<timestamp>.mp4
```

**Example:**
```
C:\Agents\my-agent\video demo\my-agent-demo-20260603-143022.mp4
```

## Video Specifications

| Setting | Value |
|---------|-------|
| **Resolution** | 1920x1080 (or native screen resolution) |
| **Frame Rate** | 30 fps |
| **Codec** | H.264 |
| **Quality** | CRF 18 (visually lossless) |
| **Format** | MP4 |
| **Audio** | None (terminal demo) |

## What Gets Recorded

1. **Intro Slide** (5 seconds)
   - Agent name and version
   - Description
   - Command count
   - Countdown timer

2. **Agent Analysis**
   - Folder structure overview
   - Discovered commands
   - Capabilities summary

3. **Test Data Generation**
   - Sample JSON, CSV, TXT, XML files
   - File locations displayed

4. **Command Execution**
   - Each discovered command runs with:
     - Command banner
     - Parameters shown
     - Output displayed
     - 3-second delay between commands

5. **Outro Slide**
   - Completion message
   - Video file path
   - File size and duration
   - Cleanup confirmation

## Configuration

Edit `config\recording-settings.json` to customize:

```json
{
  "video": {
    "codec": "libx264",
    "preset": "slow",
    "crf": 18,
    "resolution": "1920x1080",
    "framerate": 30
  },
  "delays": {
    "betweenCommands": 3000,
    "introSlide": 5000
  },
  "cleanup": {
    "deleteTestData": true
  }
}
```

## Parameters

| Parameter | Required | Description |
|-----------|----------|-------------|
| `-AgentPath` | Yes | Path to the agent folder |
| `-ConfigPath` | No | Custom configuration file path |
| `-Verbose` | No | Show detailed output |

## Examples

### Basic Usage

```powershell
.\AgentDemoCreator.ps1 -AgentPath "C:\Agents\my-agent"
```

### With Verbose Output

```powershell
.\AgentDemoCreator.ps1 -AgentPath "C:\Agents\my-agent" -Verbose
```

### With Custom Config

```powershell
.\AgentDemoCreator.ps1 -AgentPath "C:\Agents\my-agent" -ConfigPath "C:\configs\custom.json"
```

## Agent Folder Structure

The tool automatically discovers and analyzes:

```
<Your Agent Folder>\
├── agent.json          ← Manifest (optional)
├── SKILL.md            ← Documentation (optional)
├── README.md           ← Documentation (optional)
├── main.ps1            ← Entry point (if exists)
├── commands\           ← Command directory
│   ├── analyze.ps1
│   ├── process.ps1
│   └── export.ps1
├── tools\              ← Tools directory
│   └── helper.exe
└── scripts\            ← Scripts directory
    └── utility.bat
```

**Discovered Items:**
- PowerShell scripts (`.ps1`)
- Executables (`.exe`)
- Batch files (`.bat`, `.cmd`)
- Functions within scripts
- Documentation files

## Test Data

Automatically generated test files:

- **JSON**: `input.json` - Sample structured data
- **CSV**: `data.csv` - Tabular test data
- **TXT**: `sample.txt` - Text content
- **XML**: `data.xml` - XML formatted data

All test files are created in `<AgentPath>\test-data\` and **automatically deleted** after the demo.

## Troubleshooting

### FFmpeg Not Found

```
FFmpeg not found. Please install FFmpeg first.
```

**Solution:**
```powershell
choco install ffmpeg
```

### Permission Errors

Run PowerShell as Administrator:
- Right-click PowerShell → Run as Administrator

### Video File Too Large

Reduce quality in `config\recording-settings.json`:
```json
{
  "video": {
    "crf": 23,    // Higher = smaller file (18-28 is good range)
    "preset": "ultrafast"
  }
}
```

### Recording Stops Early

Check:
- FFmpeg process not interrupted
- Sufficient disk space
- PowerShell window not minimized during recording

### Poor Video Quality

Increase quality settings:
```json
{
  "video": {
    "crf": 15,    // Lower = better quality
    "preset": "slow"
  }
}
```

## How It Works

```
┌─────────────────────────────────────────────────────────┐
│  1. LOAD MODULES                                        │
│  • Import all PowerShell modules                        │
│  • Check dependencies                                   │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│  2. ANALYZE AGENT                                       │
│  • Scan agent folder recursively                        │
│  • Find scripts, executables, commands                  │
│  • Parse documentation                                  │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│  3. GENERATE TEST DATA                                  │
│  • Create JSON, CSV, TXT, XML files                     │
│  • Store in test-data folder                            │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│  4. START RECORDING                                     │
│  • Launch FFmpeg screen capture                         │
│  • Configure for high quality                           │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│  5. SHOW INTRO SLIDE                                    │
│  • Display agent name, version, description             │
│  • 5-second countdown                                   │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│  6. EXECUTE COMMANDS                                    │
│  • Run each discovered command                          │
│  • Show banners, parameters, output                     │
│  • 3-second delay between commands                      │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│  7. STOP RECORDING                                      │
│  • Gracefully stop FFmpeg                               │
│  • Verify MP4 file created                              │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│  8. CLEANUP                                             │
│  • Delete test data files                               │
│  • Display video info (path, size, duration)            │
└─────────────────────────────────────────────────────────┘
```

## Tips for Best Results

1. **Close unnecessary applications** - Reduces distractions in recording
2. **Set display to 1920x1080** - Ensures native resolution capture
3. **Disable notifications** - Prevents popups during recording
4. **Clean desktop** - Professional appearance
5. **Use dark theme** - Better contrast for terminal
6. **Test with small agent first** - Verify setup before large demos

## File Structure

```
Agent demo video creator\
├── AgentDemoCreator.ps1       # Main script
├── SETUP.ps1                   # Dependency installer
├── README.md                   # This file
├── modules\
│   ├── TerminalFormatter.ps1   # Visual formatting
│   ├── ScreenRecorder.ps1      # FFmpeg wrapper
│   ├── AgentAnalyzer.ps1       # Folder analysis
│   ├── TestDataGenerator.ps1   # Sample data creation
│   ├── CommandExecutor.ps1     # Command execution
│   └── DemoOrchestrator.ps1    # Main orchestrator
├── config\
│   └── recording-settings.json # Configuration
└── logs\                       # Log files (future)
```

## Support

For issues or questions:
1. Check the Troubleshooting section
2. Run with `-Verbose` flag for detailed output
3. Verify all dependencies are installed

## License

MIT License - Free to use and modify.
