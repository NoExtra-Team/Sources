@ECHO OFF
@CLS

REM -----------------------------------------------------------------------------------
REM -*- NOEXTRA PROGRAM RMAC AND COMPRESSION PRG -*-
REM -----------------------------------------------------------------------------------

SET NAME=LOADER
SET NAMEASMFILE=%NAME%.S
SET NAMEPRGFILE=%NAME%.PRG
SET NAMETOSFILE=%NAME%.TOS
SET NAMEERRFILE=%NAME%.ERR
SET NAMETXTFILE=%NAME%.ASM
SET NAMEBAKFILE=%NAME%.S.bak

del *.bak 2>NUL 1>NUL
del %NAMEPRGFILE% 2>NUL 1>NUL
del %NAMETOSFILE% 2>NUL 1>NUL
del %NAMETXTFILE% 2>NUL 1>NUL
del %NAMEERRFILE% 2>NUL 1>NUL

SET FOLDER-BIN=E:\Steem\E\RMAC\
SET RMAC-EXE=%FOLDER-BIN%rmac-2.2.24-win64.exe
SET RMAC-EXE-NEW=%FOLDER-BIN%rmac-2.7.3-win64.exe
SET OPTIONS-RMAC=-px -v -m68000 -l%NAMETXTFILE% -e%NAMEERRFILE%
SET OPTIONS-RMAC-DEBUG=-px -v -s -m68000 -l%NAMETXTFILE% -e%NAMEERRFILE%

SET PROGRAM=%RMAC-EXE%
IF NOT EXIST %RMAC-EXE% GOTO :Error_Tools_Access

::
:: http://rmac.is-slick.com/manual/rmac.html#the-command-line
::
:: -px  -> Generate executable with extended debug symbols
:: -v   -> Exports the list of all the sections
:: -s   -> Warns about non optimized jumps
:: -m   -> Switch CPU type
::
SET FOLDER-UPX=E:\Steem\E\UPX\
SET UPX-EXE=%FOLDER-UPX%upx-3.96-win64.exe
SET OPTIONS-UPX=--best --crp-ms=99999 --nrv2b

SET PROGRAM=%UPX-EXE%
IF NOT EXIST %UPX-EXE% GOTO :Error_Tools_Access

ECHO -------------------------------------------------------------------------
ECHO -*-         NOEXTRA PROGRAM RMAC AND COMPRESSION COMPILATION          -*-
ECHO -------------------------------- ASSEMBLE -------------------------------
ECHO %RMAC-EXE% %OPTIONS-RMAC% %NAMEASMFILE%
ECHO -------------------------------------------------------------------------
%RMAC-EXE-NEW% %OPTIONS-RMAC% %NAMEASMFILE%
IF ERRORLEVEL 1 GOTO :Error_Execution
ECHO ------------------------- COMPILED! -----------------------------
%UPX-EXE% %OPTIONS-UPX% %NAMEPRGFILE% -o %NAMETOSFILE%
IF ERRORLEVEL 1 GOTO :Error_Execution
ECHO ------------------------ COMPRESSED! ------------------------
del %NAMEERRFILE% 2>NUL 1>NUL
del %NAMETXTFILE% 2>NUL 1>NUL
del %NAMEBAKFILE% 2>NUL 1>NUL
GOTO :End_label

:Error_Tools_Access
ECHO --------------------- NO TOOL(S) ACCESS -------------------
ECHO %PROGRAM% NOT FOUND !
GOTO :End_label

:Error_Execution
ECHO ------------------------ CREATION ERROR(S) ---------------------
IF EXIST %NAMEERRFILE% TYPE %NAMEERRFILE%
ECHO -------------------------- TEST ISSUES -------------------------
GOTO :End_label

:Error_label
ECHO ----------------------------- ERROR(S) --------------------------
GOTO :End_label

:End_label
PAUSE
@ECHO ON