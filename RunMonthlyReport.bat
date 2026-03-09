@echo off
setlocal enabledelayedexpansion

:: Fetch database credentials from environment variables
set DB_CONNECTION=%ORACLE_AUDIT_CONNECTIONSTRING%
set DB_CONNECTION_RR=%ORACLE_AUDIT_CONNECTIONSTRING_RR%



:: Accept Start and End Dates as arguments
set START_DATE=%1
set END_DATE=%2

:: Convert the date format from dd/MM/yyyy to yyyy-MM-dd using PowerShell
for /f %%a in ('powershell -command "(Get-Date '%START_DATE%').ToString('yyyy-MM-dd')"') do set "START_DATE=%%a"
for /f %%a in ('powershell -command "(Get-Date '%END_DATE%').ToString('yyyy-MM-dd')"') do set "END_DATE=%%a"

:: List of System IDs
::set "SYSTEM_ID_LIST=GSGWAHS"
set "SYSTEM_ID_LIST=GSGWAHS SWAHS SESIAHS NCAHS NSCCAHS CHW SSWAHS"
::set "SYSTEM_ID_LIST=CHW" -- For Test

:: Print out the environment variables to debug
echo Database Connection: !DB_CONNECTION!
echo Database Connection: !DB_CONNECTION_RR!

:: Initialize current date to start date
set "CURRENT_DATE=!START_DATE!"

:loopStart
    :: Disable ECHO and VERIFY
    echo set echo off verify off >> C:\Share\P2Sentinel\settings.sql

    :: Enable spooling to capture output in a log file
    echo spool C:\Share\P2Sentinel\sql_output.log >> C:\Share\P2Sentinel\settings.sql

:: Check if we've passed the end date
if "!CURRENT_DATE!" gtr "!END_DATE!" (
    goto :loopEnd
)

echo Running scripts for date: !CURRENT_DATE!

    :: Use SQL*Plus to call the stored procedure and output the view name to a file
    echo Executing execute_procedure.sql...
    echo exit | sql !DB_CONNECTION! @C:\Share\P2Sentinel\execute_procedure.sql !CURRENT_DATE!>> C:\Share\P2Sentinel\Execute_procedure_log.log 2>&1
         if %errorlevel% neq 0 (
    echo An error occurred while executing execute_procedure.sql. Check Execute_procedure_log.log.
        exit /b %errorlevel%
    )

    :: Convert date format from YYYY-MM-DD to YYYYMMDD
    set "formatted_date=!CURRENT_DATE!"
    set "formatted_date=!formatted_date:-=!"
    
    :: For example, if the view name is supposed to be 'vw_ppa_extract_' concatenated with the date in YYYYMMDD format:
    set "EXTRACT_VIEW_NAME=vw_ppa_extract_!formatted_date!"
    set "SESSION_VIEW_NAME=vw_ppa_session_!formatted_date!"
    set "PATIENT_VIEW_NAME=vw_ppa_patient_!formatted_date!"
    set "EVENT_VIEW_NAME=vw_ppa_auditevent_f_mv_!formatted_date!"

    :: Nested loop for each SYSTEM_ID
  ::  for %%S in (!SYSTEM_ID_LIST!) do (
    ::    echo Executing Generate_csv.sql for view: !EXTRACT_VIEW_NAME! and SYSTEM_ID: %%S
   ::    echo exit | sql !DB_CONNECTION! @C:\Share\Generate_csv.sql %%S !EXTRACT_VIEW_NAME!>> C:\Share\GenerateSQL.log 2>&1
   :: )
    :: Nested loop for each SYSTEM_ID
for %%S in (!SYSTEM_ID_LIST!) do (
    echo Creating directory C:\Share\P2Sentinel\%%S
    mkdir C:\Share\P2Sentinel\%%S 2>nul
    echo Executing Generate_csv.sql for view: !EXTRACT_VIEW_NAME! and SYSTEM_ID: %%S
    sql !DB_CONNECTION_RR! @C:\Share\P2Sentinel\Generate_csv.sql %%S !EXTRACT_VIEW_NAME! >> C:\Share\P2Sentinel\GenerateCSV_log.log 2>&1
    echo Finished Executing Generate_csv.sql for view: !EXTRACT_VIEW_NAME! and SYSTEM_ID: %%S
    if !errorlevel! neq 0 (
        echo An error occurred while executing Generate_csv.sql.
        exit /b !errorlevel!
    )
        echo Error Check point . Before File Transfer.bat
          :: Call FileTransfer.bat to transfer the generated file
    :: call C:\Share\P2Sentinel\FileTransfer.bat %%S !formatted_date! 
   )
)
     echo Dropping views now.

     echo Executing drop_dynamic_view.sql for view: !EXTRACT_VIEW_NAME! !SESSION_VIEW_NAME! !PATIENT_VIEW_NAME! !EVENT_VIEW_NAME!
    echo exit | sql !DB_CONNECTION! @C:\Share\P2Sentinel\drop_dynamic_view.sql !EXTRACT_VIEW_NAME! >> C:\Share\P2Sentinel\drop_dynamic_view.log 2>&1
    echo exit | sql !DB_CONNECTION! @C:\Share\P2Sentinel\drop_dynamic_view.sql !SESSION_VIEW_NAME! >> C:\Share\P2Sentinel\drop_dynamic_view.log 2>&1
    echo exit | sql !DB_CONNECTION! @C:\Share\P2Sentinel\drop_dynamic_view.sql !PATIENT_VIEW_NAME! >> C:\Share\P2Sentinel\drop_dynamic_view.log 2>&1
    echo exit | sql !DB_CONNECTION! @C:\Share\P2Sentinel\drop_dynamic_view.sql !EVENT_VIEW_NAME!   >> C:\Share\P2Sentinel\drop_dynamic_view.log 2>&1
    :: Increment the date by one day using PowerShell command
    for /f %%a in ('powershell -command "(Get-Date !CURRENT_DATE!).AddDays(1).ToString('yyyy-MM-dd')"') do set "CURRENT_DATE=%%a"


goto :loopStart

:loopEnd
:: Loop ended

