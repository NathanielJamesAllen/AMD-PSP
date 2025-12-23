@echo off

REM set "ScriptPath=%~dp0"

Set SystemPath=System32
if exist c:\windows\sysnative\pnputil.exe Set SystemPath=sysnative

echo Running master.bat ...
powershell -NoProfile -executionpolicy Bypass -File "%~dp0remove_amdpsp.ps1"

REM start "Installing AMD PSP Driver v.5.17.0" "%ScriptPath%install_amdpsp.bat"
