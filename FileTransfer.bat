@echo off
SETLOCAL ENABLEDELAYEDEXPANSION

:: Define the path to WinSCP
SET "WinSCPPath=C:\Share\WinSCP\WinSCP.com"

:: Define your SFTP server host
SET "Host=10.140.78.36"

:: Define your SFTP server password, ensure to escape special characters
SET "Password=zaf6<b*6RN|*"

:: Accept SYSTEMID as a parameter from the calling script
SET "SYSTEMID=%~1"

:: Set default username based on SYSTEMID
SET "Username=hn_%SYSTEMID%au"

:: Adjust username for special cases
IF "%SYSTEMID%"=="SWAHS" (
    SET "Username=hn_swahsau"
) ELSE IF "%SYSTEMID%"=="CHW" (
    SET "Username=hn_alexau"
) ELSE IF "%SYSTEMID%"=="NSCCAHS" (
    SET "Username=hn_nscchau"
) ELSE IF "%SYSTEMID%"=="NSCCH" (
    SET "Username=hn_nscchau"
) ELSE IF "%SYSTEMID%"=="GSGWAHS" (
    SET "Username=hn_gsgwau"
) ELSE IF "%SYSTEMID%"=="SSWAHS" (
    SET "Username=hn_sswhau"
) ELSE IF "%SYSTEMID%"=="SESIAHS" (
    SET "Username=hn_sesiau"
) ELSE IF "%SYSTEMID%"=="NCAHS" (
    SET "Username=hn_ncahau"
)

:: Define the local directory path based on SYSTEMID
SET "LocalDir=C:\Share\P2Sentinel\%SYSTEMID%"

:: Define the remote directory path
SET "RemoteDir=/home/!Username!/archive/"

:: Check if the local directory exists, if not, create it
IF NOT EXIST "!LocalDir!" (
    MKDIR "!LocalDir!"
)

:: Define the archive directory path within the local directory
SET "ArchiveDir=!LocalDir!\archive"

:: Check if the archive directory exists, if not, create it
IF NOT EXIST "!ArchiveDir!" (
    MKDIR "!ArchiveDir!"
)

:: Transfer all files from the local SYSTEMID directory to the remote directory
"%WinSCPPath%" /command ^
    "option batch abort" ^
    "option confirm off" ^
    "option transfer binary" ^
    "open sftp://!Username!:!Password!@!Host!/" ^
    "put ""!LocalDir!\*"" ""!RemoteDir!/""" ^
    "exit"

:: Move the transferred files to the archive directory
MOVE "!LocalDir!\*" "!ArchiveDir!"

ENDLOCAL
