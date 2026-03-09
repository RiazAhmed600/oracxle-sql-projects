@echo off
setlocal enabledelayedexpansion

:: Reading the starting date from last_date.txt
FOR /F %%x IN (last_date.txt) DO SET startdate=%%x

:: Trimming any extra spaces
SET startdate=!startdate:~0,10!


:: Calculating the next date using PowerShell
FOR /F "usebackq" %%i IN (`powershell -command "[DateTime]::ParseExact('%startdate%', 'dd/MM/yyyy', [Globalization.CultureInfo]::InvariantCulture).AddDays(1).ToString('dd/MM/yyyy')"`) DO SET nextdate=%%i
SET startdate=!nextdate:~0,10!
echo Starting from: %startdate%
FOR /F "usebackq" %%i IN (`powershell -command "[DateTime]::ParseExact('%startdate%', 'dd/MM/yyyy', [Globalization.CultureInfo]::InvariantCulture).AddDays(30).ToString('dd/MM/yyyy')"`) DO SET nextdate=%%i
echo Next date to process: %nextdate%

:: Here's where you run the monthly report
echo Running monthly report...
echo RunMonthlyReport.bat %startdate% %nextdate%
:: Uncomment the next line to actually run the report
Call RunMonthlyReport.bat %startdate% %nextdate%

:: Update the last_date.txt with the new date without any trailing spaces
echo %nextdate%>last_date.txt
echo Monthly report completed.
echo Updated last_date.txt with next date.

endlocal
exit 