@echo off

REM Group can only be tested with a samba or NT/AD configured with a
REM testname computer
SET WPKGCMDPARAMS= %WPKGCMDPARAMS% /applymultiple /host:willnevermatch /domainname:willnevermatch /ip:10.0.0.1 /os:willnevermatch
REM Local Variables:
REM mode: cmd
REM comment-start: "REM "
REM comment-end: ""
REM End:
