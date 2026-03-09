@echo off
setlocal enabledelayedexpansion

:: Define the stop date
SET stopdate=07/03/2025

:: Reading the starting date from last_date.txt
FOR /F %%x IN (last_date.txt) DO SET startdate=%%x

:: Trimming any extra spaces from the start date
SET startdate=!startdate:~0,10!

:: Check if the starting date is beyond the stop date using PowerShell
FOR /F %%i IN ('powershell -command "$startdate = Get-Date '!startdate!'; $stopdate = Get-Date '%stopdate%'; if ($startdate -ge $stopdate) { Write-Output 'true' } else { Write-Output 'false' }"') DO (
    SET "datecheck=%%i"
)

IF "!datecheck!"=="true" (
    echo Reached or exceeded the stop date of %stopdate%. Exiting script.
    exit /b
)

:: If the script hasn't exited, then we can proceed
FOR /L %%G IN (1,1,14) DO (
    :: Calculate the next date using PowerShell
    FOR /F "usebackq" %%i IN (`powershell -command "$date = [DateTime]::ParseExact('!startdate!', 'dd/MM/yyyy', [Globalization.CultureInfo]::InvariantCulture).AddDays(1); $date.ToString('dd/MM/yyyy')"`) DO SET nextdate=%%i

    :: Check if the calculated next date is beyond the stop date
    FOR /F %%a IN ('powershell -command "$date = Get-Date '!nextdate!'; $stopdate = Get-Date '%stopdate%'; if ($date -ge $stopdate) { Write-Output 'true' } else { Write-Output 'false' }"') DO SET "datecheck=%%a"

    IF "!datecheck!"=="true" (
        echo Reached or exceeded the stop date of %stopdate%. Exiting script.
        goto :updateLastDate
    )

    :: Run the monthly report for the current date
    echo Running monthly report for the date: !startdate!
    Call RunMonthlyReport.bat !startdate! !nextdate!

    :: Update startdate for the next loop iteration
    SET startdate=!nextdate!

    :: Update the last_date.txt with the current date
    echo !startdate! > last_date.txt
)
    FOR /F "usebackq" %%i IN (`powershell -command "$date = [DateTime]::ParseExact('!startdate!', 'dd/MM/yyyy', [Globalization.CultureInfo]::InvariantCulture).AddDays(1); $date.ToString('dd/MM/yyyy')"`) DO SET startdate=%%i
:updateLastDate
:: Update the last_date.txt with the last processed date
echo !startdate! > last_date.txt
echo Updated last_date.txt with the last processed date: !startdate!

:endScript
echo Script ended.
endlocal
exit /b
exit /b
