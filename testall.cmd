@echo off
if "%1" == "" goto standard
set WPKGVERSION=-%1
:standard
set RUN=""
	for /D %%i in (test*) do call testset.cmd %%i
