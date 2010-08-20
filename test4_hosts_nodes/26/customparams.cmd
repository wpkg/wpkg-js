@echo off

REM Group can only be tested with a samba or NT/AD configured with a
REM testname computer
SET WPKGCMDPARAMS= %WPKGCMDPARAMS% /applymultiple /host:willnevermatch /domainname=willnevermatch /ip:192.168.0.0 /os:os1
REM Local Variables:
REM mode: cmd
REM comment-start: "REM "
REM comment-end: ""
REM End:
