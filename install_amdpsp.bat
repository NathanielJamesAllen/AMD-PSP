@echo off

REM Path to the amdpsp.inf file
set INF_PATH=%~dp0amdpsp.inf

echo Installing AMD PSP driver version 5.17.0 ...
pnputil /add-driver "%INF_PATH%" /install

echo AMD PSP driver version is 5.17.0 ...
pause
