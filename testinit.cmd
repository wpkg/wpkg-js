@echo off

REM clear old logs and results
echo.
for %%F in ( "%~dp0logs\*" )    do del /F /Q "%%~F" >NUL 2>&1 && echo "%%~F" deleted ...
echo.
for %%F in ( "%~dp0results\*" ) do del /F /Q "%%~F" >NUL 2>&1 && echo "%%~F" deleted ...

REM clear wpkg.xml file
echo.
copy /Y /V "%~dp0\wpkgempty.xml" "%~dp0\wpkg.xml"

REM clear variables
echo.
set RUN=
set WPKGCMDPARAMS=
set WPKGVERSION=
