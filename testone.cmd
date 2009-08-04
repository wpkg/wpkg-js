@echo off
if "%3" == "" goto standard
set WPKGVERSION=-%3
:standard
echo Doing %1 %2...
copy /y %1\packages.xml %1\99\packages.xml >nul
cscript wpkg%WPKGVERSION%.js /base:%1\%2\ /config:%1\%2\config.xml /synchronize /noforcedremove /nonotify /logfilePattern:"wpkg%WPKGVERSION%-%1-%2-[mm]-[ss].log" >results/%1-%2%WPKGVERSION%%RUN%.txt
if exist compare\%1\%2\wpkg.xml goto compare-ok
md compare\%1 >nul
md compare\%1\%2 >nul
copy wpkg.xml compare\%1\%2\
:compare-ok
cscript wpkg%WPKGVERSION%.js /base:%1\%2\ /config:%1\%2\config.xml /logLevel:3 /query:a /nonotify /logLevel:0 >results/%1-%2%WPKGVERSION%%RUN%-results.txt

rem echo n | comp wpkg.xml compare\%1\%2\wpkg.xml
fc /L /N wpkg.xml compare\%1\%2\wpkg.xml >nul
if errorlevel 1 goto error
goto ok
:error
echo Test %1 %2 failed.
copy wpkg.xml results\%1-%2%WPKGVERSION%-error-wpkg.xml >nul
rem if "%2" == "99" copy wpkgempty.xml wpkg.xml
rem if "%RUN%" == "2nd" set RUN="3rd"
rem if "%RUN%" == "" set RUN="2nd"
rem if "%RUN%" == "2nd" call testone.cmd %1 %2
:ok
rem set RUN=
