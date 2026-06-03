# QUICK START GUIDE

## 3-Step Setup (First Time Only)

### Step 1: Install Chocolatey (if not already installed)
Run PowerShell as Administrator:
```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
```

### Step 2: Install Dependencies
```powershell
cd "C:\SunShine\Agents\Agent demo video creator"
.\SETUP.ps1
```

### Step 3: Create Your First Demo
```powershell
.\AgentDemoCreator.ps1 -AgentPath "C:\Path\To\Your\Agent"
```

---

## Common Commands

### Check if FFmpeg is installed
```powershell
ffmpeg -version
```

### Install FFmpeg
```powershell
choco install ffmpeg -y
```

### Create demo video
```powershell
.\AgentDemoCreator.ps1 -AgentPath "C:\Agents\my-agent"
```

### Create demo with verbose output
```powershell
.\AgentDemoCreator.ps1 -AgentPath "C:\Agents\my-agent" -Verbose
```

---

## What You'll Get

**Output Location:**
```
<YourAgentFolder>\video demo\<agent-name>-demo-<timestamp>.mp4
```

**Example:**
```
C:\Agents\my-agent\video demo\my-agent-demo-20260603-143022.mp4
```

**Video Quality:**
- Resolution: 1920x1080 (or your screen resolution)
- Frame Rate: 30 fps
- Quality: High (CRF 18)
- Format: MP4 (H.264)

---

## Quick Troubleshooting

| Problem | Solution |
|---------|----------|
| "FFmpeg not found" | Run: `choco install ffmpeg` |
| "Access denied" | Run PowerShell as Administrator |
| Video too large | Edit `config\recording-settings.json`, change CRF to 23 |
| No commands found | Ensure agent folder has .ps1, .exe, or .bat files |
| Recording fails | Close other applications, try again |

---

## Tips

✅ **Before Recording:**
- Close unnecessary applications
- Disable Windows notifications
- Set display to 1920x1080 (if possible)
- Clean up desktop

✅ **For Better Videos:**
- Use descriptive agent names
- Add README.md or SKILL.md to agent folder
- Organize commands in folders (commands/, tools/, scripts/)
- Test agent commands manually first

✅ **During Recording:**
- Don't minimize PowerShell window
- Don't switch to other applications
- Let the script run automatically

---

## Need Help?

1. Run with verbose output:
   ```powershell
   .\AgentDemoCreator.ps1 -AgentPath "..." -Verbose
   ```

2. Check README.md for detailed documentation

3. Verify dependencies:
   ```powershell
   .\SETUP.ps1
   ```

---

## Example Session

```powershell
# Navigate to tool directory
cd "C:\SunShine\Agents\Agent demo video creator"

# Run setup (first time only)
.\SETUP.ps1

# Create demo video
.\AgentDemoCreator.ps1 -AgentPath "C:\Agents\sample-agent"

# Video will be saved to:
# C:\Agents\sample-agent\video demo\sample-agent-demo-20260603-143022.mp4
```

---

**That's it! Happy recording! 🎬**
