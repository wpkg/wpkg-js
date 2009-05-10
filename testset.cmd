@echo off
if "%2" == "" goto standard
set WPKGVERSION=-%2
:standard
set RUN=""
for /L %%j in (1,1,99) do if exist %1\%%j call testone.cmd %1 %%j
rem call testone.cmd %1 99
