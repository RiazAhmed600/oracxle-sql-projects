-- generate_csv.sql

-- Declare variables
DEFINE v_systemid = '&1'
DEFINE v_view_name = '&2'

-- Adjusting the settings to prevent saving the SQL query to the CSV file
SET TERMOUT OFF
SET VERIFY OFF
SET FEEDBACK OFF
SET HEADING OFF
SET ECHO OFF

-- Extract the date value for the filename directly from v_view_name
COLUMN tmp_date NEW_VALUE v_datetime_format NOPRINT
SELECT SUBSTR('&&v_view_name', INSTR('&&v_view_name', '_', -1) + 1) AS tmp_date FROM DUAL;

-- Determine the directory based on SYSTEM_ID
DEFINE spool_dir = 'C:\Share\P2Sentinel\'
-- For NSCCH and NSCCAHS, use the NSCCAHS directory
DEFINE spool_dir_nsccahs = 'C:\Share\P2Sentinel\NSCCAHS\'

-- Set the directory and filename
COLUMN spool_directory NEW_VALUE v_spool_directory NOPRINT
SELECT 
  CASE 
    WHEN '&&v_systemid' IN ('NSCCH', 'NSCCAHS') THEN '&spool_dir_nsccahs'
    ELSE '&spool_dir' || '&&v_systemid' || '\'
  END AS spool_directory
FROM DUAL;

-- Set the filename format
COLUMN spool_filename NEW_VALUE v_spool_filename NOPRINT
SELECT 
  CASE 
    WHEN '&&v_systemid' IN ('NSCCH', 'NSCCAHS') THEN 'hn_nscchau_'
    WHEN '&&v_systemid' = 'SWAHS' THEN 'hn_swahsau_'
    WHEN '&&v_systemid' = 'NCAHS' THEN 'hn_ncahau_'
    WHEN '&&v_systemid' = 'CHW' THEN 'hn_alexau_'
    WHEN '&&v_systemid' = 'SSWAHS' THEN 'hn_sswhau_'
    ELSE 'hn_' || LOWER(REGEXP_REPLACE('&&v_systemid', 'AHS$', '')) || 'au_'
  END || '&&v_datetime_format' || '.csv' AS spool_filename
FROM DUAL;

-- Start spooling to the dynamically determined directory and filename
SPOOL &&v_spool_directory&&v_spool_filename

-- Script settings for CSV generation
SET PAGESIZE 0
SET TRIMOUT ON
SET TRIMSPOOL ON
SET TAB OFF
SET LINESIZE 32767
SET WRAP OFF

-- The CSV header
SELECT 'STARTTIME,USERID,USERFIRSTNAME,USERLASTNAME,USERROLE,PATIENTID,PATIENTIDASSIGNINGAUTHORITY,PATIENTLASTNAME,PATIENTFIRSTNAME,PATIENTOTHERNAME,PATIENTDOB,VISITID,VISITIDASSIGNINGAUTHORITY,VISITFACILITYCODE,EVENT,DESCRIPTION'
FROM DUAL;

-- The CSV content
SELECT 
    STARTTIME || ',' || 
    USERID || ','||
    USERFIRSTNAME || ',' || 
    USERLASTNAME || ',' || 
    USERROLE || ','|| 
    PATIENTID || ',' || 
    PATIENTIDASSIGNINGAUTHORITY || ',' || 
    PATIENTLASTNAME || ','||
    PATIENTFIRSTNAME || ',' || 
    PATIENTOTHERNAME || ','|| 
    PATIENTDOB || ',' || 
    VISITID || ','||
    VISITIDASSIGNINGAUTHORITY || ',' || 
    VISITFACILITYCODE || ',' || 
    EVENT || ','||
    '"' || NVL(REPLACE(DESCRIPTION, '"', '""'), 'NA') || '"' 
FROM  cr_ohcp_ohaudit2.&&v_view_name
WHERE systemid = DECODE('&&v_systemid', 'NSCCH', 'NSCCAHS', 'NSCCAHS', 'NSCCAHS', '&&v_systemid');

-- Stop spooling
SPOOL OFF

-- Exit SQL*Plus
EXIT;
