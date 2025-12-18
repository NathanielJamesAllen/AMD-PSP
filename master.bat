@echo off

set "ScriptPath=%~dp0"

echo Running master.bat ...
powershell -NoProfile -executionpolicy Bypass -File "%~dp0remove_amdpsp.ps1"

REM start "Installing AMD PSP Driver v.5.17.0" "%ScriptPath%install_amdpsp.bat"
pause