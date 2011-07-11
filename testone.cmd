@echo off
if "%3" == "" goto standard
set WPKGVERSION=-%3
:standard
REM clear old logs and results
del /F /Q "%~dp0logs\*-%1-%2-*" >NUL 2>&1
del /F /Q "%~dp0results\%1-%2*" >NUL 2>&1

echo Doing %1 %2...
copy /y %1\packages.xml %1\99\packages.xml >nul

set WPKGCMDPARAMS= /synchronize /noforcedremove /nonotify
IF EXIST "%1\customparams.cmd" CALL "%1\customparams.cmd" %1 %2
IF EXIST "%1\%2\customparams.cmd" CALL "%1\%2\customparams.cmd" %1 %2

cscript wpkg%WPKGVERSION%.js /base:%1\%2\ /config:%1\%2\config.xml  %WPKGCMDPARAMS%  /logfilePattern:"wpkg%WPKGVERSION%-%1-%2-[mm]-[ss].log" >results/%1-%2%WPKGVERSION%%RUN%.txt

if exist compare\%1\%2\wpkg.xml goto compare-ok
md compare\%1 >nul
md compare\%1\%2 >nul
copy wpkg.xml compare\%1\%2\
:compare-ok
cscript wpkg%WPKGVERSION%.js /base:%1\%2\ /config:%1\%2\config.xml /logLevel:3 /query:a /nonotify /logLevel:0 >results/%1-%2%WPKGVERSION%%RUN%-results.txt

IF EXIST "%1\customcompare.cmd" goto custom1
IF EXIST "%1\%2\customcompare.cmd" goto custom2

fc /L /N wpkg.xml compare\%1\%2\wpkg.xml >nul
if errorlevel 1 goto error
goto ok

:custom1
CALL "%1\customcompare.cmd" %1 %2
if errorlevel 1 goto error
goto ok

:custom2
CALL "%1\%2\customcompare.cmd" %1 %2
if errorlevel 1 goto error
goto ok

:error
echo Test %1 %2 failed.
copy wpkg.xml results\%1-%2%WPKGVERSION%-error-wpkg.xml >nul
:ok
