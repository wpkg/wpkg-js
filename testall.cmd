@echo off
if "%1" == "" goto standard
set WPKGVERSION=-%1
:standard
set RUN=""
for /F %%i in ('dir /AD /ON /B test*') do (
    call testset.cmd %%i
)
rem for /D %%i in (test*) do call testset.cmd %%i
