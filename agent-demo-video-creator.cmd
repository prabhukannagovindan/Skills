@echo off
REM Agent Demo Video Creator - Command Line Wrapper
REM Usage: agent-demo-video-creator [command] [options]

setlocal enabledelayedexpansion

set "TOOL_PATH=C:\SunShine\Agents\Agent demo video creator"
set "POWERSHELL=powershell.exe -NoProfile -ExecutionPolicy Bypass"

if "%~1"=="" goto :help
if "%~1"=="help" goto :help
if "%~1"=="--help" goto :help
if "%~1"=="-h" goto :help

if "%~1"=="setup" (
    echo Running setup...
    %POWERSHELL% -Command "& '%TOOL_PATH%\SETUP.ps1'"
    goto :end
)

if "%~1"=="create-demo" (
    if "%~2"=="" (
        echo ERROR: Agent path required
        echo Usage: agent-demo-video-creator create-demo ^<agent-path^>
        goto :end
    )
    echo Creating demo video for: %2
    %POWERSHELL% -Command "& '%TOOL_PATH%\AgentDemoCreator.ps1' -AgentPath '%2'"
    goto :end
)

if "%~1"=="demo" (
    if "%~2"=="" (
        echo ERROR: Agent path required
        echo Usage: agent-demo-video-creator demo ^<agent-path^>
        goto :end
    )
    echo Creating demo video for: %2
    %POWERSHELL% -Command "& '%TOOL_PATH%\AgentDemoCreator.ps1' -AgentPath '%2'"
    goto :end
)

if "%~1"=="record" (
    if "%~2"=="" (
        echo ERROR: Agent path required
        echo Usage: agent-demo-video-creator record ^<agent-path^>
        goto :end
    )
    echo Recording demo for: %2
    %POWERSHELL% -Command "& '%TOOL_PATH%\AgentDemoCreator.ps1' -AgentPath '%2'"
    goto :end
)

echo Unknown command: %1
goto :help

:help
echo.
echo Agent Demo Video Creator
echo =========================
echo.
echo Usage:
echo   agent-demo-video-creator ^<command^> ^[options^]
echo.
echo Commands:
echo   create-demo ^<agent-path^    Create demo video for an agent
echo   demo ^<agent-path^           Shortcut for create-demo
echo   record ^<agent-path^         Shortcut for create-demo
echo   setup                        Install dependencies (FFmpeg, etc.)
echo   help                         Show this help message
echo.
echo Examples:
echo   agent-demo-video-creator create-demo C:\Agents\my-agent
echo   agent-demo-video-creator demo C:\Agents\my-agent
echo   agent-demo-video-creator setup
echo.
echo Tool Location: %TOOL_PATH%
echo.

:end
endlocal
