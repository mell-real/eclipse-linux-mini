@echo off
setlocal
wsl bash -lc "cd \"$(wslpath '%~dp0')\" && chmod +x scripts/*.sh && ./scripts/build-iso.sh"
if errorlevel 1 (
  echo.
  echo Build failed. Read the WSL output above.
  pause
  exit /b 1
)
echo.
echo ISO created in output\
pause
