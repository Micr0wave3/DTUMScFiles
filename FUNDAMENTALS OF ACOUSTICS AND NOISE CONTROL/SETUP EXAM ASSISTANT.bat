@echo off
rem Double-click to set up / repair the offline exam assistant.
rem Optional: drag nothing, just run. Add -Test to ask a test question at the end,
rem or -DryRun to only report what would change.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup-exam-assistant.ps1" %*
echo.
pause
