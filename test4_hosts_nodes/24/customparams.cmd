@echo off

REM Group can only be tested with a samba or NT/AD configured with a
REM testname computer
SET WPKGCMDPARAMS= %WPKGCMDPARAMS% /applymultiple /host:name1 /ip:10.0.0.1 /domainname:willnevermatch /os:willnevermatch
REM Local Variables:
REM mode: cmd
REM comment-start: "REM "
REM comment-end: ""
REM End:
