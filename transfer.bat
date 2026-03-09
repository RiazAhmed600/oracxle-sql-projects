@echo off
SETLOCAL ENABLEDELAYEDEXPANSION

:: Define the path to WinSCP
SET "WinSCPPath=C:\Share\WinSCP\WinSCP.com"

:: Define your SFTP server host
SET "Host=10.140.78.36"

:: Define your SFTP server password, ensure to escape special characters
SET "Password=zaf6<b*6RN|*"

:: Define the list of system IDs
::SET "SYSTEM_ID_LIST=GSGWAHS"
SET "SYSTEM_ID_LIST=GSGWAHS SWAHS NSCCH SESIAHS NSCCAHS CHW SSWAHS"

:: Loop through each SYSTEMID and perform the file transfer
FOR %%I IN (%SYSTEM_ID_LIST%) DO (
    SET "SYSTEMID=%%I"
    SET "FilePrefix=hn_%%Iau"

    :: Set default username
    SET "Username=hn_%%Iau"

    :: Adjust username and file prefix for special cases
    IF "%%I"=="SWAHS" (
        SET "Username=hn_swahsau"
    ) ELSE IF "%%I"=="CHW" (
        SET "Username=hn_alexau"
    ) ELSE IF "%%I"=="NSCCAHS" (
        SET "Username=hn_nscchau"
    ) ELSE IF "%%I"=="NSCCH" (
        SET "Username=hn_nscchau"
    ) ELSE IF "%%I"=="GSGWAHS" (
        SET "Username=hn_gsgwau"
    ) ELSE IF "%%I"=="SSWAHS" (
        SET "Username=hn_sswhau"
    ) ELSE IF "%%I"=="SESIAHS" (
        SET "Username=hn_sesiau"
    ) ELSE IF "%%I"=="NCAHS" (
        SET "Username=hn_ncahau"
    )

    :: Set file prefix to match username for all SYSTEMIDs
    SET "FilePrefix=!Username!"

    :: Define the local directory path based on SYSTEMID
    SET "LocalDir=C:\Share\%%I"

    :: Define the remote directory path
    SET "RemoteDir=/home/!Username!/archive"/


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
        "put ""!LocalDir!\!FilePrefix!_*"" ""!RemoteDir!/""" ^
        "exit"

            :: Move the transferred files to the archive directory
    MOVE "!LocalDir!\!FilePrefix!_*" "!ArchiveDir!"
)

ENDLOCAL
